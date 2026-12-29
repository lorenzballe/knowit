package com.astuto.app

import android.view.View
import android.widget.RemoteViews

/// Cards from Explore on the home screen, the same for everybody and only
/// today: two of them, or four where the widget is tall enough, each the
/// app's card on its subject's colour, and each opening itself in Explore.
/// The next ones take their place every few hours.
///
/// Everything it shows was written down by the app the last time it ran,
/// today's cards and the next fortnight's, so it turns over at midnight
/// whether or not the app is opened. The class keeps the name it shipped
/// with, when these cards were called today's shelf: a widget already on a
/// home screen stays there.
class AstutShelfWidget : DrawnWidget() {
    override fun draw(on: Desk): RemoteViews {
        val snap = on.snap
        val knobs = on.knobs
        // Made narrow by the reader, it shows one card rather than two
        // slivers of them.
        val across = if (on.width >= 230) 2 else 1
        val down = if (on.height >= 240) 2 else 1
        val wide = (on.width - (across + 1) * GAP) / across
        val tall = (on.height - (down + 1) * GAP) / down
        val shown = pick(on, snap.explore, across * down, wide, tall)

        val views = on.views(R.layout.astut_shelf_widget)
        val some = shown.isNotEmpty()
        views.setViewVisibility(R.id.shelf_cards, if (some) View.VISIBLE else View.GONE)
        views.setViewVisibility(R.id.shelf_message, if (some) View.GONE else View.VISIBLE)
        views.setViewVisibility(R.id.shelf_row_1, if (down > 1) View.VISIBLE else View.GONE)
        if (!some) {
            val title = snap.text("shelfTitle").ifEmpty { on.word(R.string.widget_shelf_label) }
            val line = on.word(R.string.widget_shelf_open)
            views.setImageViewBitmap(R.id.shelf_message, on.message(R.drawable.mark_explore, title, line))
            views.setContentDescription(R.id.shelf_message, "$title. $line")
        }
        for (i in CARDS.indices) {
            val card = if (i % 2 < across) shown.getOrNull(i / 2 * across + i % 2) else null
            views.setViewVisibility(
                CARDS[i],
                if (card != null) View.VISIBLE else if (i % 2 < across) View.INVISIBLE else View.GONE,
            )
            if (card == null) continue
            views.setImageViewResource(
                GROUNDS[i], if (card.hard) R.drawable.card_core else R.drawable.card_fill,
            )
            views.setInt(GROUNDS[i], "setColorFilter", card.ground)
            views.setViewVisibility(RINGS[i], if (card.hard) View.VISIBLE else View.GONE)
            views.setInt(RINGS[i], "setColorFilter", card.color)
            val plan = Plan.of(on.type, card.question, wide, tall, knobs.tile, Step.tile(knobs), knobs)
            views.setImageViewBitmap(FACES[i], on.sheet(wide, tall) { card(card, plan, knobs) })
            views.setContentDescription(FACES[i], "${card.topic}. ${card.question}")
            views.setOnClickPendingIntent(
                CARDS[i],
                AstutWidget.openApp(
                    on.context, AstutWidget.CODE_SHELF + i, "shelf.home",
                    card.id, AstutWidget.PLACE_SHELF,
                ),
            )
        }
        // Between the cards, Explore itself.
        views.setOnClickPendingIntent(
            android.R.id.background,
            AstutWidget.openApp(
                on.context, AstutWidget.CODE_SHELF + CARDS.size, "shelf.home",
                null, AstutWidget.PLACE_SHELF,
            ),
        )
        return views
    }

    /// [count] of [cards] for this turn of the day, going round them: of
    /// those whose questions stand whole with their subjects on a card this
    /// size, for as long as there are enough. The day has eight, so a long
    /// one gives way to another here and is met in the app.
    private fun pick(
        on: Desk, cards: List<WidgetCard>, count: Int, width: Float, height: Float,
    ): List<WidgetCard> {
        val knobs = on.knobs
        val steps = Step.tile(knobs).take(2)
        val fitting = cards.filter {
            Plan.of(on.type, it.question, width, height, knobs.tile, steps, knobs).words.whole
        }
        if (fitting.size < count) return cards.sortedBy { it.question.length }.take(count)
        val start = (on.snap.turn * count) % fitting.size
        return List(count) { fitting[(start + it) % fitting.size] }
    }

    private companion object {
        /// The room round the cards and between them, as the layout has it.
        const val GAP = 8f

        val CARDS = intArrayOf(R.id.shelf_card_0, R.id.shelf_card_1, R.id.shelf_card_2, R.id.shelf_card_3)
        val GROUNDS = intArrayOf(R.id.shelf_ground_0, R.id.shelf_ground_1, R.id.shelf_ground_2, R.id.shelf_ground_3)
        val RINGS = intArrayOf(R.id.shelf_ring_0, R.id.shelf_ring_1, R.id.shelf_ring_2, R.id.shelf_ring_3)
        val FACES = intArrayOf(R.id.shelf_face_0, R.id.shelf_face_1, R.id.shelf_face_2, R.id.shelf_face_3)
    }
}
