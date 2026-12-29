package com.astuto.app

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/// An AudioServiceActivity, which is a FlutterActivity that shares its
/// Flutter engine with audio_service's media service, so a lesson read
/// aloud goes on, and its lock-screen controls answer, with the activity
/// gone (lib/courses/voice_background.dart). Everything below is the
/// FlutterActivity's as before.
class MainActivity : AudioServiceActivity() {
    /// The widget whose tap opened the app, and the card it named, until
    /// Dart asks for it: "from", and for a card "card" and "in".
    private var widgetOpen: Map<String, String>? = null

    /// The channel the app listens on, to be told a tap has come in.
    private var widgetChannel: MethodChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        noteWidget(intent)
    }

    /// A tap on a widget while the app is running: the activity is
    /// single-top, so the tap arrives here rather than as a second app.
    /// Dart is told at once, as well as asking on coming back to the
    /// foreground; whichever asks first takes it.
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (noteWidget(intent)) widgetChannel?.invokeMethod("opened", null)
    }

    private fun noteWidget(intent: Intent?): Boolean {
        if (noteLink(intent)) return true
        val from = intent?.getStringExtra(AstutWidget.EXTRA_FROM) ?: return false
        val open = mutableMapOf("from" to from)
        intent.getStringExtra(AstutWidget.EXTRA_CARD)?.let { open["card"] = it }
        intent.getStringExtra(AstutWidget.EXTRA_IN)?.let { open["in"] = it }
        widgetOpen = open
        // Said once: a recreated activity must not report the same tap again.
        intent.removeExtra(AstutWidget.EXTRA_FROM)
        intent.removeExtra(AstutWidget.EXTRA_CARD)
        intent.removeExtra(AstutWidget.EXTRA_IN)
        return true
    }

    /// A card's link on the site, astutetheapp.com/c/<id>, tapped in a chat
    /// or a browser: the card the app is to open on its own, said the way a
    /// widget's tap says one ("from" link, "in" link). And an invitation's,
    /// astutetheapp.com/invito?c=<code> (Invita un amico): the code the app
    /// is to take ("from" link, "in" invite, "code"), read as Dart reads it
    /// (WidgetOpen.inviteCodeOfLink).
    private fun noteLink(intent: Intent?): Boolean {
        val i = intent ?: return false
        if (i.action != Intent.ACTION_VIEW) return false
        val url = i.data ?: return false
        val host = url.host?.lowercase() ?: return false
        if (host != "astutetheapp.com" && host != "www.astutetheapp.com") return false
        val parts = url.pathSegments.filter { it.isNotEmpty() }
        if (parts.size == 1 && (parts[0] == "invito" || parts[0] == "invito.html")) {
            val code = url.getQueryParameter("c")
            if (code.isNullOrEmpty()) return false
            widgetOpen = mapOf("from" to "link", "in" to "invite", "code" to code)
            // Said once: a recreated activity must not take the same code again.
            i.data = null
            return true
        }
        if (parts.size != 2 || parts[0] != "c") return false
        val id = parts[1].removeSuffix(".html")
        if (id.isEmpty()) return false
        widgetOpen = mapOf("from" to "link", "card" to id, "in" to "link")
        // Said once: a recreated activity must not open the same card again.
        i.data = null
        return true
    }

    private fun canPinWidget(): Boolean =
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            AppWidgetManager.getInstance(this).isRequestPinAppWidgetSupported

    /// The launcher's own dialog, which puts the card widget on the home
    /// screen, with the reader's own card in it: drawn first, as the widgets
    /// are, away from this thread. [asked] is told whether the dialog came.
    private fun pinWidget(asked: (Boolean) -> Unit) {
        if (!canPinWidget() || Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return asked(false)
        DrawnWidget.queue.execute {
            val card = try {
                val views = AstutWidget().sample(applicationContext)
                Bundle().apply { putParcelable(AppWidgetManager.EXTRA_APPWIDGET_PREVIEW, views) }
            } catch (e: RuntimeException) {
                null
            }
            runOnUiThread {
                fun ask(shown: Bundle?) = AppWidgetManager.getInstance(this)
                    .requestPinAppWidget(ComponentName(this, AstutWidget::class.java), shown, null)
                asked(
                    try {
                        ask(card)
                    } catch (e: RuntimeException) {
                        // Too much picture for this phone, then without it.
                        card != null && ask(null)
                    }
                )
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // The home-screen widgets cannot run Dart, so the app hands them what
        // they will need — today's cards and Explore's, and the same for
        // each of the next fourteen mornings, the streak and the week — and
        // asks them all to redraw. It also asks which widgets are placed, and
        // which one opened the app and on which card, so it can open it.
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "astut/widget")
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "update" -> {
                    val data = call.arguments as? Map<*, *>
                    if (data == null) {
                        result.error("bad_args", "expected a map", null)
                    } else {
                        AstutWidget.store(this, data)
                        AstutWidget.refreshAll(this)
                        result.success(null)
                    }
                }
                "installed" -> result.success(AstutWidget.installed(this))
                // Whether the launcher puts a widget on the home screen when
                // the app asks (Android 8 and later, where it says so), and
                // the asking.
                "canPin" -> result.success(canPinWidget())
                "pin" -> pinWidget { result.success(it) }
                "takeOpenedFrom" -> {
                    result.success(widgetOpen)
                    widgetOpen = null
                }
                else -> result.notImplemented()
            }
        }
        widgetChannel = channel

        // Where this install came from, for measurement (lib/measure/
        // install.dart): which app installed it — Google Play, or something
        // else — and whether the phone is one of Firebase Test Lab's, which
        // is where Google Play's pre-launch robots run. The same channel an
        // iPhone answers TestFlight on.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "astut/install")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "installSource" -> result.success(
                        mapOf("installer" to installer(), "testLab" to inTestLab())
                    )
                    else -> result.notImplemented()
                }
            }
    }

    /// The package that installed the app: com.android.vending for Google
    /// Play, another store's, or null for an install by hand.
    private fun installer(): String? = try {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            packageManager.getInstallSourceInfo(packageName).installingPackageName
        } else {
            installerBeforeR()
        }
    } catch (e: Exception) {
        null
    }

    /// The same, asked the only way a phone older than Android 11 knows.
    @Suppress("DEPRECATION")
    private fun installerBeforeR(): String? =
        packageManager.getInstallerPackageName(packageName)

    /// Firebase Test Lab marks its phones with this setting, and the Play
    /// pre-launch report's robots run there.
    private fun inTestLab(): Boolean = try {
        Settings.System.getString(contentResolver, "firebase.test.lab") == "true"
    } catch (e: Exception) {
        false
    }
}
