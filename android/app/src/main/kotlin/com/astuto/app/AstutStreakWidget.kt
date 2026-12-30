package com.astuto.app

import android.util.SizeF
import android.content.Context
import android.widget.RemoteViews
import kotlin.math.min

/// The streak on the home screen: the days in a row, large, and the week
/// under it — seven dots, filled for a day read through, the last one
/// today's.
///
/// It reads what the app last wrote. A streak survives a day not read yet
/// and the days the reader's freezes cover, so the mornings after the app
/// last ran still show it, with today's dot open; past those it cannot be
/// vouched for, and the widget asks for today's five instead.
class AstutStreakWidget : DrawnWidget() {
    override fun draw(on: Desk): RemoteViews {
        val snap = on.snap
        val knobs = on.knobs
        val name = maxOf(knobs.head, 11f)
        val title = snap.text("streakTitle").ifEmpty { "Astute" }
        val week = snap.week
        val days = snap.streak
        val start = if (snap.known) snap.text("streakStart") else on.word(R.string.widget_streak_open)

        val views = on.views(R.layout.astut_streak_widget)
        views.setImageViewBitmap(R.id.streak_face, on.sheet {
            val edge = Step.MARGIN
            val room = width - 2 * edge
            head(
                R.drawable.mark_streak, title, name, edge, edge, room,
                Shades.faded(Shades.CREAM, 0.92f), Shades.FLAME,
            )
            val top = edge + Sheet.tall(name)
            val foot = if (week.isEmpty()) height - edge else height - edge - WEEK
            if (days > 0) {
                // As tall as the widget has room for, and a numeral's own air
                // at its left taken off: it stands under the flame and over
                // the first day.
                val most = min((foot - top) * 0.75f, 110f)
                numeral("$days", edge - 2, top, foot - top, room, most, Shades.CREAM)
            } else {
                val across = min(room, 260f)
                val down = foot - top - 16
                words(
                    on.type.set(start, across, down, knobs.most(width, height), 11f, 1.1f),
                    edge, top + 8, Shades.CREAM,
                )
            }
            // The week: a dot a day over its initial.
            val across = if (room < 100) DOT - 2 else DOT
            val pitch = (min(room, 240f) - across) / 6
            week.forEachIndexed { i, (read, initial) ->
                val x = edge + i * pitch
                val today = i == 6
                dot(
                    x, foot + (DOT - across) / 2, across, read,
                    Shades.faded(Shades.CREAM, if (read) 1f else if (today) 0.92f else 0.4f),
                    if (today) 1.7f else 1.4f,
                )
                initial(initial, x + across / 2, foot + DOT + 4, if (today) 0.95f else 0.62f)
            }
        })
        views.setContentDescription(
            R.id.streak_face, if (days > 0) snap.text("streakText") else "$title. $start",
        )
        // The streak is no card: a tap opens Today, where the day is.
        views.setOnClickPendingIntent(
            android.R.id.background,
            AstutWidget.openApp(on.context, AstutWidget.CODE_STREAK, "streak.home"),
        )
        return views
    }

    /// Two cells by two.
    override fun usual(context: Context): SizeF = SizeF(170f, 190f)

    private companion object {
        const val DOT = 10f

        /// The height of the week: a dot, a little air, an initial.
        const val WEEK = 27f
    }
}
