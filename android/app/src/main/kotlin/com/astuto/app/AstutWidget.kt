package com.astuto.app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews
import java.util.concurrent.atomic.AtomicInteger

/// The next card to read today, on the home screen, drawn as the app draws a
/// card: the subject's colour for a ground, its mark and name over the
/// question, the question as large as the widget has room for, and a foot
/// with the streak when it leaves one. Once the five are read, a card from
/// Explore, another every few hours, and the foot says where it is from.
///
/// Everything it shows was written down by the app the last time it ran:
/// the widget reads it back and picks the card for today's date, so it
/// turns over at midnight whether or not the app is opened. Tapping it
/// opens that very card in the app.
class AstutWidget : DrawnWidget() {
    override fun draw(on: Desk): RemoteViews {
        val snap = on.snap
        val knobs = on.knobs
        // The five read, the widget turns to Explore's cards.
        val turned = if (snap.done && knobs.explore) snap.explore else emptyList()
        val given = turned.getOrNull(snap.turn % turned.size.coerceAtLeast(1)) ?: snap.card
        val resting = given.question.isEmpty()
        val card = if (!resting) given else WidgetCard(
            question = on.word(R.string.widget_card_empty), ink = Shades.CREAM,
        )
        val place = if (turned.isEmpty()) PLACE_TODAY else PLACE_SHELF
        val five = snap.five.map { it.read }
        val foot = when {
            resting -> null
            turned.isNotEmpty() -> Foot(snap.text("shelfFrom"), R.drawable.mark_explore, five)
            snap.done -> Foot(snap.text("footDone"), R.drawable.mark_check, five)
            snap.streak > 0 -> Foot(snap.text("footStreak"), R.drawable.mark_streak, five)
            else -> Foot(snap.text("footPlain"), dots = five)
        }

        val views = on.views(R.layout.astut_widget)
        views.setImageViewResource(
            R.id.card_ground, if (card.hard) R.drawable.widget_core else R.drawable.widget_background,
        )
        views.setInt(R.id.card_ground, "setColorFilter", card.ground)
        views.setViewVisibility(R.id.card_ring, if (card.hard) View.VISIBLE else View.GONE)
        views.setInt(R.id.card_ring, "setColorFilter", card.color)
        val most = knobs.most(on.width, on.height)
        val plan = Plan.of(
            on.type, card.question, on.width, on.height, most, Step.card(most, knobs), knobs,
        )
        views.setImageViewBitmap(R.id.card_face, on.sheet {
            card(
                card, plan, knobs, foot,
                mark = if (resting) R.drawable.mark_today else Marks.of(card.subject),
            )
        })
        views.setContentDescription(
            R.id.card_face,
            listOf(card.topic, card.question, foot?.text ?: "").filter { it.isNotEmpty() }
                .joinToString(". "),
        )
        views.setOnClickPendingIntent(
            android.R.id.background, openApp(on.context, CODE_CARD, "card.home", card.id, place),
        )
        return views
    }

    companion object {
        internal const val PREFS = "astut_widget"

        /// The four of them.
        private val all = listOf(AstutWidget(), AstutStreakWidget(), AstutFiveWidget(), AstutShelfWidget())

        /// Keeps what the app handed over, all of it, for all four widgets:
        /// words and numbers as they come, and each day of a calendar map
        /// under its own key.
        fun store(context: Context, data: Map<*, *>) {
            val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            prefs.clear()
            for ((key, value) in data) {
                if (key !is String) continue
                when (value) {
                    is String -> prefs.putString(key, value)
                    is Boolean -> prefs.putBoolean(key, value)
                    is Number -> prefs.putInt(key, value.toInt())
                    is Map<*, *> -> value.forEach { (day, line) ->
                        if (day is String && line is String) prefs.putString("${key}_$day", line)
                    }
                }
            }
            prefs.apply()
        }

        private val asked = AtomicInteger()

        /// Redraws every widget of Astute on the home screen. Asked again
        /// before it has begun, it does it once, with the latest.
        fun refreshAll(context: Context) {
            val app = context.applicationContext
            val turn = asked.incrementAndGet()
            queue.execute {
                if (turn != asked.get()) return@execute
                val manager = AppWidgetManager.getInstance(app)
                for (widget in all) {
                    for (id in placed(app, manager, widget)) widget.show(app, manager, id)
                }
                leaveSamples(app, all)
            }
        }

        private fun placed(context: Context, manager: AppWidgetManager, widget: DrawnWidget) =
            manager.getAppWidgetIds(ComponentName(context, widget.javaClass))

        /// The extras that name the widget a tap came from, the card it
        /// landed on, and where that card lives: [PLACE_TODAY] or
        /// [PLACE_SHELF].
        internal const val EXTRA_FROM = "astut_widget_from"
        internal const val EXTRA_CARD = "astut_widget_card"
        internal const val EXTRA_IN = "astut_widget_in"

        /// One of today's five, opened on Today.
        internal const val PLACE_TODAY = "today"

        /// One of Explore's, opened there.
        internal const val PLACE_SHELF = "shelf"

        /// A request code for every place on a widget that can be tapped.
        /// Two pending intents for the same activity with the same code are
        /// one intent, and the last one made would carry its card into all
        /// of them.
        internal const val CODE_CARD = 100
        internal const val CODE_FIVE = 200
        internal const val CODE_SHELF = 300
        internal const val CODE_STREAK = 400

        /// Tapping a widget opens the app, saying which widget it was and,
        /// on a card, which card and where it lives, so the app opens it.
        internal fun openApp(
            context: Context,
            code: Int,
            from: String,
            card: String? = null,
            place: String? = null,
        ): PendingIntent {
            val intent = Intent(context, MainActivity::class.java).putExtra(EXTRA_FROM, from)
            if (!card.isNullOrEmpty()) intent.putExtra(EXTRA_CARD, card)
            if (!place.isNullOrEmpty()) intent.putExtra(EXTRA_IN, place)
            return PendingIntent.getActivity(
                context,
                code,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        }

        /// The widgets placed on the home screen, as "kind.home", one entry
        /// per widget.
        fun installed(context: Context): List<String> {
            val manager = AppWidgetManager.getInstance(context)
            return listOf("card.home", "streak.home", "five.home", "shelf.home")
                .zip(all).flatMap { (name, widget) ->
                    List(placed(context, manager, widget).size) { name }
                }
        }
    }
}
