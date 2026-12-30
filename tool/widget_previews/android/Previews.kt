package com.astuto.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapShader
import android.graphics.Canvas
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.Shader
import android.os.Bundle
import android.util.SizeF
import android.view.View
import android.view.ViewGroup
import android.widget.FrameLayout
import android.widget.RemoteViews
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.FixMethodOrder
import org.junit.Test
import org.junit.runner.RunWith
import org.junit.runners.MethodSorters
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode
import java.io.File
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale
import kotlin.math.ceil

// Draws Android's home-screen widgets to pictures, from the very code and
// layouts the app has (android/app/src/main) and from what the app really
// hands them (samples.json, written by tool/widget_samples.dart), so that
// they can be seen and checked without a phone. Robolectric runs them, with
// Android's own drawing code under it. draw.sh compiles and runs this.
//
// Three classes: Pictures draws the widgets on every sort of screen and day;
// Census, with the bank's questions, one to a line, says how large each would
// be set on every size of widget, and how many would be cut; Gallery draws the
// pictures the app itself carries for the phone's widget gallery
// (res/drawable-<language>-nodpi/widget_preview_*.webp).

private val out = File(System.getProperty("astut.out")!!).apply { mkdirs() }
private val samples by lazy { JSONObject(File(System.getProperty("astut.samples")!!).readText()) }
private val questions by lazy {
    File(System.getProperty("astut.questions")!!).readLines().filter { it.isNotBlank() }
}

/// The sizes the widgets have on a home screen, in dp.
private class Screen(val name: String, val small: SizeF, val medium: SizeF, val large: SizeF)

private val pixel = Screen("Pixel 411", SizeF(177f, 196f), SizeF(372f, 196f), SizeF(372f, 408f))
private val screens = listOf(
    Screen("small 320", SizeF(136f, 142f), SizeF(288f, 142f), SizeF(288f, 300f)),
    Screen("360", SizeF(156f, 166f), SizeF(328f, 166f), SizeF(328f, 348f)),
    pixel,
    Screen("on its side", SizeF(240f, 118f), SizeF(496f, 118f), SizeF(496f, 252f)),
    Screen("tablet", SizeF(230f, 236f), SizeF(476f, 236f), SizeF(476f, 488f)),
)

/// What the drawing classes share: the app's store, and a launcher's way of
/// showing a widget.
abstract class Drawing {
    protected val context: Context get() = RuntimeEnvironment.getApplication()

    /// Writes [sample] down as the app would, and reads it back [later] days
    /// after, at [hour].
    internal fun snap(sample: JSONObject?, later: Int = 0, hour: Int = 10): Snapshot {
        AstutWidget.store(context, sample?.let(::map) ?: emptyMap<String, Any>())
        val at = Calendar.getInstance()
        if (sample != null) {
            at.time = SimpleDateFormat("yyyy-MM-dd", Locale.US).parse(sample.getString("date"))!!
        }
        at.add(Calendar.DAY_OF_YEAR, later)
        at.set(Calendar.HOUR_OF_DAY, hour)
        return Snapshot(context.getSharedPreferences(AstutWidget.PREFS, Context.MODE_PRIVATE), at)
    }

    private fun map(json: JSONObject): Map<String, Any> = json.keys().asSequence().associateWith {
        val value = json.get(it)
        if (value is JSONObject) map(value) else value
    }

    protected fun speak(language: String) =
        RuntimeEnvironment.setQualifiers("+$language")

    /// The view the launcher would make of [views], [size] dp large.
    protected fun inflate(views: RemoteViews, size: SizeF): View {
        val d = context.resources.displayMetrics.density
        val host = FrameLayout(context)
        val view = views.apply(context, host)
        host.addView(view, ViewGroup.LayoutParams(-1, -1))
        fun exact(dp: Float) = View.MeasureSpec.makeMeasureSpec((dp * d).toInt(), View.MeasureSpec.EXACTLY)
        host.measure(exact(size.width), exact(size.height))
        host.layout(0, 0, host.measuredWidth, host.measuredHeight)
        return host
    }

    internal fun draw(widget: DrawnWidget, snap: Snapshot, size: SizeF): View {
        val d = context.resources.displayMetrics.density
        return inflate(widget.draw(Desk(context, snap, size.width, size.height, d)), size)
    }

    protected val card = AstutWidget()
    protected val streak = AstutStreakWidget()
    protected val five = AstutFiveWidget()
    protected val shelf = AstutShelfWidget()
}

@RunWith(RobolectricTestRunner::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(qualifiers = "w411dp-h891dp-420dpi")
@FixMethodOrder(MethodSorters.NAME_ASCENDING)
class Pictures : Drawing() {

    /// Rows of views on a Home Screen's picture, with a gap between them.
    private fun page(name: String, rows: List<List<View>>, dark: Boolean = false, quality: Int = 100) {
        val gap = 48
        val wide = rows.maxOf { row -> row.sumOf { it.width + gap } } + gap
        val tall = rows.sumOf { row -> row.maxOf { it.height } + gap } + gap
        val bitmap = Bitmap.createBitmap(wide, tall, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val (from, to) = if (dark) 0xFF1A1F33.toInt() to 0xFF08080F.toInt() else 0xFFB8CCE6.toInt() to 0xFFEDE0D6.toInt()
        canvas.drawPaint(Paint().apply {
            shader = LinearGradient(0f, 0f, wide.toFloat(), tall.toFloat(), from, to, Shader.TileMode.CLAMP)
        })
        var y = gap
        for (row in rows) {
            var x = gap
            for (view in row) {
                canvas.save()
                canvas.translate(x.toFloat(), y.toFloat())
                view.draw(canvas)
                canvas.restore()
                x += view.width + gap
            }
            y += row.maxOf { it.height } + gap
        }
        File(out, "$name.png").outputStream().use { bitmap.compress(Bitmap.CompressFormat.PNG, quality, it) }
        println("drawn: $name ${wide}x$tall")
    }

    private fun home(name: String, sample: JSONObject?, screen: Screen, dark: Boolean) {
        val s = snap(sample)
        page(
            name,
            listOf(
                listOf(draw(card, s, screen.small), draw(streak, s, screen.small), draw(five, s, screen.medium)),
                listOf(draw(card, s, screen.medium), draw(shelf, s, screen.medium)),
                listOf(draw(card, s, screen.large), draw(five, s, screen.large), draw(shelf, s, screen.large)),
            ),
            dark,
        )
    }

    @Test
    fun a_everyReader() {
        for ((i, name) in samples.keys().asSequence().sorted().withIndex()) {
            speak(name.substringBefore('-'))
            home("home-$name", samples.getJSONObject(name), pixel, i % 2 == 0)
        }
    }

    @Test
    fun b_everyScreen() {
        speak("en")
        for (name in listOf("en-two", "en-long")) {
            for (screen in screens) {
                home("${screen.name.replace(' ', '-')}-$name", samples.getJSONObject(name), screen, false)
            }
        }
    }

    /// As small as a launcher lets a reader make them.
    @Test
    fun b_smallest() {
        speak("en")
        page("smallest", listOf("en-two", "en-long").map { name ->
            val s = snap(samples.getJSONObject(name))
            listOf(
                draw(card, s, SizeF(110f, 110f)), draw(streak, s, SizeF(110f, 110f)),
                draw(five, s, SizeF(180f, 110f)), draw(shelf, s, SizeF(180f, 110f)),
                draw(five, s, SizeF(180f, 250f)), draw(shelf, s, SizeF(180f, 250f)),
            )
        })
    }

    @Test
    fun c_daysAway() {
        speak("en")
        for (name in listOf("en-two", "en-done")) {
            val sample = samples.getJSONObject(name)
            page("away-$name", listOf(0, 1, 2, 3, 20).map { day ->
                val s = snap(sample, day, 8)
                listOf(
                    draw(card, s, pixel.small), draw(streak, s, pixel.small),
                    draw(five, s, pixel.medium), draw(shelf, s, pixel.medium),
                )
            }, dark = true)
        }
    }

    @Test
    fun d_beforeTheAppHasRun() {
        for (language in listOf("en", "de", "ja")) {
            speak(language)
            home("unknown-$language", null, pixel, true)
        }
    }

    @Test
    fun e_hardCards() {
        speak("en")
        val sample = JSONObject(samples.getJSONObject("en-two").toString()).put("hard", true)
        val all = JSONObject(sample.getString("knobs"))
        fun listed(key: String): String {
            val list = org.json.JSONArray(if (key == "fiveJson") sample.getString(key) else sample.getJSONObject("shelf").getString(key))
            for (i in 0 until list.length()) list.getJSONObject(i).put("hard", i % 2 == 0)
            return list.toString()
        }
        val today = sample.getString("date")
        sample.getJSONObject("shelf").put(today, listed(today))
        home("hard", sample, pixel, false)
        // The day done, turned to a hard card of Explore's; the numbers moved.
        sample.put("done", true).put("knobs", all.put("footEnd", 2).put("head", 16).put("tile", 22).toString())
        home("knobs", sample, pixel, true)
    }

    /// The whole way: placed by a launcher, sized, changed, and put on the
    /// home screen by the app, with nothing thrown on the way.
    @Test
    fun f_asPlaced() {
        speak("en")
        snap(samples.getJSONObject("en-two"))
        val manager = AppWidgetManager.getInstance(context)
        val shadow = org.robolectric.Shadows.shadowOf(manager)
        for ((widget, layout) in listOf(
            card to R.layout.astut_widget, streak to R.layout.astut_streak_widget,
            five to R.layout.astut_five_widget, shelf to R.layout.astut_shelf_widget,
        )) {
            val id = shadow.createWidget(widget.javaClass, layout)
            manager.updateAppWidgetOptions(id, Bundle().apply {
                putInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 372)
                putInt(AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH, 496)
                putInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 118)
                putInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 196)
            })
            widget.show(context, manager, id)
            manager.updateAppWidgetOptions(id, Bundle().apply {
                putParcelableArrayList(
                    AppWidgetManager.OPTION_APPWIDGET_SIZES,
                    arrayListOf(SizeF(372f, 408f), SizeF(496f, 252f), SizeF(600f, 408f)),
                )
            })
            widget.show(context, manager, id)
            widget.sample(context)
        }
        assertEquals(listOf("card.home", "streak.home", "five.home", "shelf.home"), AstutWidget.installed(context))
        AstutWidget.refreshAll(context)
        DrawnWidget.queue.submit {}.get()
    }

}

/// The pictures of the widgets that the app carries for the phone's gallery,
/// where one shows them (Android 14 and before, and a phone the app has not
/// run on yet): the widgets themselves, on the same few cards as the
/// iPhone's gallery, in every language of the app.
@RunWith(RobolectricTestRunner::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(qualifiers = "w411dp-h891dp-480dpi")
class Gallery : Drawing() {
    @Test
    fun pictures() {
        val gallery = JSONObject(File(System.getProperty("astut.gallery")!!).readText())
        for (language in gallery.keys()) {
            speak(language)
            val snap = snap(gallery.getJSONObject(language))
            val folder = File(out, if (language == "en") "drawable-nodpi" else "drawable-$language-nodpi")
            folder.mkdirs()
            for ((name, widget) in listOf("card" to card, "streak" to streak, "five" to five, "explore" to shelf)) {
                val size = widget.usual(context)
                val view = draw(widget, snap, size)
                val plain = Bitmap.createBitmap(view.width, view.height, Bitmap.Config.ARGB_8888)
                view.draw(Canvas(plain))
                // The corners the phone would give it.
                val picture = Bitmap.createBitmap(view.width, view.height, Bitmap.Config.ARGB_8888)
                val corner = 24 * context.resources.displayMetrics.density
                Canvas(picture).drawRoundRect(
                    0f, 0f, view.width.toFloat(), view.height.toFloat(), corner, corner,
                    Paint(Paint.ANTI_ALIAS_FLAG).apply {
                        shader = BitmapShader(plain, Shader.TileMode.CLAMP, Shader.TileMode.CLAMP)
                    },
                )
                File(folder, "widget_preview_$name.webp").outputStream().use {
                    assertTrue(picture.compress(Bitmap.CompressFormat.WEBP_LOSSLESS, 100, it))
                }
            }
        }
        println("the gallery in ${gallery.length()} languages")
    }
}

/// How every question of the bank would stand on every size of widget.
@RunWith(RobolectricTestRunner::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(qualifiers = "en-w411dp-h891dp-420dpi")
class Census {
    @Test
    fun everyQuestion() {
        val type = Typeset(RuntimeEnvironment.getApplication())
        val knobs = Knobs()
        fun say(name: String, plans: List<Plan>) {
            val sizes = plans.map { it.words.size }.sorted()
            fun at(p: Double) = "%.1f".format(sizes[((sizes.size - 1) * p).toInt()])
            fun share(n: Int) = "%.2f%%".format(n * 100.0 / plans.size)
            println(
                "$name: cut ${share(plans.count { !it.words.whole })}, no head ${share(plans.count { !it.step.head })}," +
                    " no foot ${share(plans.count { !it.step.foot })}, size p1 ${at(0.01)} p10 ${at(0.1)} p50 ${at(0.5)} p90 ${at(0.9)}",
            )
        }
        for (screen in screens) {
            println("== ${screen.name}")
            for ((name, size) in listOf("small" to screen.small, "medium" to screen.medium, "large" to screen.large)) {
                val most = knobs.most(size.width, size.height)
                say(name, questions.map { Plan.of(type, it, size.width, size.height, most, Step.card(most, knobs), knobs) })
            }
            for ((name, size) in listOf("explore 2" to screen.medium, "explore 4" to screen.large)) {
                val down = if (size.height >= 240) 2 else 1
                val wide = (size.width - 24) / 2
                val tall = (size.height - (down + 1) * 8) / down
                say(name, questions.map { Plan.of(type, it, wide, tall, knobs.tile, Step.tile(knobs), knobs) })
            }
            var without = 0
            var named = 0
            var days = 0
            for (start in 0 until questions.size - 5 step 23) {
                days++
                val cards = List(5) { i ->
                    WidgetCard(question = questions[(start + i * 131) % questions.size], topic = "Subject", read = i < 2)
                }
                val rows = RowsPlan.of(type, cards, screen.large.width, screen.large.height, knobs.head, knobs)
                if (rows.rows.all { it.words == null }) without++
                if (rows.step.named) named++
            }
            println("five: days without the questions $without, with the read ones named $named, of $days")
        }
    }
}
