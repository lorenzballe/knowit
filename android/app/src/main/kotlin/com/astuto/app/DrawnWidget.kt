package com.astuto.app

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.appwidget.AppWidgetProviderInfo
import android.content.ComponentName
import android.content.Context
import android.graphics.Bitmap
import android.os.Build
import android.os.Bundle
import android.util.Log
import android.util.SizeF
import android.widget.RemoteViews
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sqrt

/// What Astute's four widgets have in common: each is drawn by the app, in
/// its own typefaces, at every size the launcher may show it at — again
/// whenever the system asks, the reader changes its size or the app has
/// something new, and never on the app's own thread.
abstract class DrawnWidget : AppWidgetProvider() {
    /// The widget, from what the app wrote down, as large as [on] says.
    internal abstract fun draw(on: Desk): RemoteViews

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        // The broadcast is kept open until the widgets are drawn, or the
        // system may put the app to sleep in the middle.
        val open: PendingResult? = goAsync()
        queue.execute {
            try {
                for (id in ids) show(context.applicationContext, manager, id)
            } finally {
                open?.finish()
            }
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        manager: AppWidgetManager,
        id: Int,
        options: Bundle,
    ) = onUpdate(context, manager, intArrayOf(id))

    /// Draws one widget on a home screen.
    internal fun show(context: Context, manager: AppWidgetManager, id: Int) {
        val sizes = sizes(context, manager.getAppWidgetOptions(id))
        attempt { less -> manager.updateAppWidget(id, views(context, sizes, less)) }
    }

    /// The widget at the size it usually has, for the dialog and the gallery
    /// that offer it.
    internal fun sample(context: Context, less: Float = 1f): RemoteViews =
        views(context, listOf(usual(context)), less)

    /// The widget at each of [sizes], for the launcher to choose from.
    private fun views(context: Context, sizes: List<SizeF>, less: Float): RemoteViews {
        val snap = Snapshot(context)
        val scale = scale(context, sizes) * less
        fun at(size: SizeF) = draw(Desk(context, snap, size.width, size.height, scale))
        return when {
            sizes.size == 1 -> at(sizes[0])
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.S -> RemoteViews(sizes.associateWith(::at))
            else -> RemoteViews(at(sizes[1]), at(sizes[0]))
        }
    }

    /// How large the widget is with nothing said about it: the width of a
    /// phone, and two rows of its home screen.
    internal open fun usual(context: Context): SizeF {
        val screen = context.resources.configuration
        return SizeF(min(screen.screenWidthDp, screen.screenHeightDp) - 44f, 190f)
    }

    /// The sizes the launcher may show the widget at, in dp: upright first,
    /// then on its side, and those of both screens of a phone that folds.
    private fun sizes(context: Context, given: Bundle?): List<SizeF> {
        val all = ArrayList<SizeF>()
        if (given != null) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                @Suppress("DEPRECATION")
                given.getParcelableArrayList<SizeF>(AppWidgetManager.OPTION_APPWIDGET_SIZES)
                    ?.let { all += it }
            }
            if (all.isEmpty()) {
                fun side(key: String) = given.getInt(key, 0).toFloat()
                all += SizeF(
                    side(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH),
                    side(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT),
                )
                all += SizeF(
                    side(AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH),
                    side(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT),
                )
                if (all.any { it.width < 40 || it.height < 40 }) all.clear()
            }
        }
        return all.filter { it.width >= 40 && it.height >= 40 }.distinct().take(MOST_SIZES)
            .ifEmpty { listOf(usual(context)) }
    }

    companion object {
        /// The widgets are drawn one after the other, away from the app's
        /// own thread.
        internal val queue: ExecutorService = Executors.newSingleThreadExecutor()

        /// Android takes no more than this many sizes of one widget.
        private const val MOST_SIZES = 16

        /// How many pixels a dp is drawn with: the screen's own, or fewer
        /// where all the sizes together would be more picture than a widget
        /// may carry, which is six bytes for every pixel of the screen.
        private fun scale(context: Context, sizes: List<SizeF>): Float {
            val screen = context.resources.displayMetrics
            val may = 4f * screen.widthPixels * screen.heightPixels
            val need = 4f * sizes.map { it.width * it.height }.sum()
            return min(screen.density, sqrt(may / max(need, 1f)))
        }

        /// Hands a widget over, and again with fewer pixels where the system
        /// says it is too much picture.
        private fun attempt(hand: (Float) -> Unit) {
            for (less in floatArrayOf(1f, 0.7f, 0.45f)) {
                try {
                    hand(less)
                    return
                } catch (e: RuntimeException) {
                    Log.w("AstutWidget", "not drawn at $less", e)
                } catch (e: OutOfMemoryError) {
                    Log.w("AstutWidget", "no memory at $less", e)
                }
            }
        }

        /// The gallery's own pictures of the widgets, on Android 15 and
        /// later: the reader's, as they would arrive. The system takes a few
        /// an hour, so they are left there once a day.
        internal fun leaveSamples(context: Context, widgets: List<DrawnWidget>) {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.VANILLA_ICE_CREAM) return
            val left = context.getSharedPreferences("astut_widget_samples", Context.MODE_PRIVATE)
            val today = Snapshot.key(java.util.Date())
            if (left.getString("day", "") == today) return
            left.edit().putString("day", today).apply()
            val manager = AppWidgetManager.getInstance(context)
            for (widget in widgets) attempt { less ->
                manager.setWidgetPreview(
                    ComponentName(context, widget.javaClass),
                    AppWidgetProviderInfo.WIDGET_CATEGORY_HOME_SCREEN,
                    widget.sample(context, less),
                )
            }
        }
    }
}

/// What a widget is drawn from: what the app wrote down, how large it is in
/// dp, and how many pixels a dp is drawn with.
internal class Desk(
    val context: Context,
    val snap: Snapshot,
    val width: Float,
    val height: Float,
    val scale: Float,
) {
    val knobs: Knobs get() = snap.knobs
    val type = Typeset(context)

    fun views(layout: Int) = RemoteViews(context.packageName, layout)

    fun word(string: Int): String = context.getString(string)

    /// A picture of the widget's words, or of a part of them.
    fun sheet(width: Float = this.width, height: Float = this.height, draw: Sheet.() -> Unit): Bitmap =
        Sheet(context, width, height, scale).apply(draw).picture

    /// What a dark widget says while it has no cards to show: its name, and
    /// [line] as large as there is room for.
    fun message(mark: Int, title: String, line: String): Bitmap = sheet {
        val name = max(knobs.head, 11f)
        val edge = Step.MARGIN
        head(mark, title, name, edge, edge, width - 2 * edge, Shades.faded(Shades.CREAM, 0.92f))
        val top = edge + Sheet.tall(name) + 10
        words(
            type.set(line, width - 2 * edge, height - top - edge, knobs.medium, 12f, 1.12f),
            edge, top, Shades.CREAM,
        )
    }

    /// A length in dp as the launcher's own pixels, for a layout.
    fun px(dp: Float): Int = (dp * context.resources.displayMetrics.density + 0.5f).toInt()
}
