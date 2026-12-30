package com.astuto.app

import android.view.View
import android.widget.RemoteViews
import kotlin.math.max
import kotlin.math.min

/// Today's five on the home screen, in their colours and in the order they
/// are read: a card read is solid with a tick, a card still to read is its
/// colour, faint, with a ring. Side by side, each with its subject's mark;
/// or, where the widget is tall enough, one above the other, each with its
/// question. Above them, how far the day has got. Each card opens itself:
/// one still to read on Today, where the deck is waiting, one read back over
/// it.
///
/// At midnight it turns to the new day's five, all still to read, dealt by
/// the app before it.
class AstutFiveWidget : DrawnWidget() {
    override fun draw(on: Desk): RemoteViews {
        val snap = on.snap
        val cards = snap.five.take(TILES.size)
        val title = snap.text("fiveTitle").ifEmpty { on.word(R.string.widget_five_label) }
        val views = on.views(R.layout.astut_five_widget)
        val tall = on.height >= 240 && cards.isNotEmpty()
        views.setViewVisibility(R.id.five_small, if (cards.isEmpty() || tall) View.GONE else View.VISIBLE)
        views.setViewVisibility(R.id.five_large, if (tall) View.VISIBLE else View.GONE)
        views.setViewVisibility(R.id.five_message, if (cards.isEmpty()) View.VISIBLE else View.GONE)

        when {
            cards.isEmpty() -> {
                val line = if (snap.known) snap.fiveLine else on.word(R.string.widget_five_open)
                views.setImageViewBitmap(R.id.five_message, on.message(R.drawable.mark_today, title, line))
                views.setContentDescription(R.id.five_message, "$title. $line")
            }
            tall -> rows(on, views, title, cards)
            else -> tiles(on, views, title, cards)
        }

        // Between the cards, the next one to read: the card Today is
        // waiting on.
        val next = cards.firstOrNull { !it.read && it.id.isNotEmpty() }
        views.setOnClickPendingIntent(
            android.R.id.background,
            AstutWidget.openApp(
                on.context, AstutWidget.CODE_FIVE + TILES.size, "five.home",
                next?.id, AstutWidget.PLACE_TODAY,
            ),
        )
        return views
    }

    /// The row over the cards, as wide as its sheet: what they are, and how
    /// far the day has got, in full where it fits and as "2/5" where it does
    /// not.
    private fun Sheet.top(on: Desk, title: String, cards: List<WidgetCard>) {
        head(
            // In from the sheet's edge by what the mark leans over it.
            R.drawable.mark_today, title, size(on.knobs), 1.5f, 0f, width - 1.5f,
            Shades.faded(Shades.CREAM, 0.92f),
            ends = listOf(on.snap.fiveLine, "${cards.count { it.read }}/${cards.size}"),
            endColor = Shades.faded(Shades.CREAM, 0.72f),
        )
    }

    private fun size(knobs: Knobs) = max(knobs.head, 11f)

    /// Side by side.
    private fun tiles(on: Desk, views: RemoteViews, title: String, cards: List<WidgetCard>) {
        val across = on.width - 2 * Step.MARGIN
        views.setImageViewBitmap(R.id.five_head, on.sheet(across, Sheet.tall(size(on.knobs))) {
            top(on, title, cards)
        })
        views.setContentDescription(R.id.five_head, "$title. ${on.snap.fiveLine}")
        // Too short for a mark and a tick, a tile keeps the mark: that it is
        // read is in its colour.
        val roomy = on.height - 2 * Step.MARGIN - Sheet.tall(size(on.knobs)) - 11 >= 66
        // And on a widget made narrow its mark is smaller.
        val wide = (across - 7 * (cards.size - 1)) / cards.size
        val near = on.px(max(0f, (MARK + 14 - wide) / 2)).coerceAtMost(on.px(5f))
        for (i in TILES.indices) {
            val card = cards.getOrNull(i)
            views.setViewVisibility(TILES[i], if (card == null) View.GONE else View.VISIBLE)
            if (card == null) continue
            val dress = Dress(card, on.knobs)
            views.setInt(FILLS[i], "setColorFilter", card.color)
            views.setInt(FILLS[i], "setImageAlpha", if (card.read) 255 else (on.knobs.waiting * 2.55f).toInt())
            views.setViewVisibility(RINGS[i], if (card.read) View.GONE else View.VISIBLE)
            views.setInt(RINGS[i], "setColorFilter", card.color)
            views.setInt(RINGS[i], "setImageAlpha", 204)
            val ticked = card.read && roomy
            val mark = Marks.of(card.subject)
            views.setViewVisibility(MARKS[i], if (mark == 0) View.INVISIBLE else View.VISIBLE)
            if (mark != 0) views.setImageViewResource(MARKS[i], mark)
            views.setInt(MARKS[i], "setColorFilter", dress.ink)
            views.setViewPadding(MARKS[i], near, near, near, near)
            views.setViewPadding(BOXES[i], 0, 0, 0, if (ticked) on.px(17f) else 0)
            views.setViewVisibility(CHECKS[i], if (ticked) View.VISIBLE else View.GONE)
            views.setInt(CHECKS[i], "setColorFilter", dress.ink)
            views.setContentDescription(TILES[i], card.topic)
            open(on, views, TILES[i], i, card)
        }
    }

    /// One above the other, each question whole: every row its own picture,
    /// as tall as its words ask for, so that a tap on it is a tap on it.
    private fun rows(on: Desk, views: RemoteViews, title: String, cards: List<WidgetCard>) {
        val name = size(on.knobs)
        val plan = RowsPlan.of(on.type, cards, on.width, on.height, name, on.knobs)
        val step = plan.step
        val across = on.width - 2 * step.edge
        val edge = on.px(step.edge)
        views.setViewPadding(R.id.five_large, edge, edge, edge, 0)
        views.setViewVisibility(R.id.five_top, if (step.head) View.VISIBLE else View.GONE)
        if (step.head) {
            views.setImageViewBitmap(R.id.five_top, on.sheet(across, Sheet.tall(name) + step.under) {
                top(on, title, cards)
            })
            views.setContentDescription(R.id.five_top, "$title. ${on.snap.fiveLine}")
        }
        for (i in ROWS.indices) {
            val card = cards.getOrNull(i)
            views.setViewVisibility(ROWS[i], if (card == null) View.GONE else View.VISIBLE)
            if (card == null) continue
            val row = plan.rows[i]
            val dress = Dress(card, on.knobs)
            val gap = if (i == cards.size - 1) 0f else step.gap
            views.setImageViewBitmap(ROWS[i], on.sheet(across, row.tall + gap) {
                tile(0f, 0f, across, row.tall, 14f, dress.fill, dress.ring)
                val words = row.words
                val line = max(RowsPlan.MARK, words?.pitch ?: 0f)
                val block = max(RowsPlan.MARK, words?.height ?: 0f)
                val y = (row.tall - block) / 2
                mark(Marks.of(card.subject), step.side, y + (line - RowsPlan.MARK) / 2, RowsPlan.MARK, dress.ink)
                val x = step.side + RowsPlan.MARK + RowsPlan.GAP
                if (words != null) {
                    words(words, x, y + (block - words.height) / 2, dress.ink)
                } else {
                    val room = across - x - step.side - (if (card.read) 15 + RowsPlan.GAP else 0f)
                    name(card.topic, 13f, x, y, line, room, dress.ink)
                }
                if (card.read) {
                    mark(R.drawable.mark_check, across - step.side - 15, y + (line - 15) / 2, 15f, dress.ink)
                }
            })
            views.setContentDescription(ROWS[i], "${card.topic}. ${card.question}")
            open(on, views, ROWS[i], i, card)
        }
    }

    /// Each card its own tap, opening that card.
    private fun open(on: Desk, views: RemoteViews, view: Int, i: Int, card: WidgetCard) {
        if (card.id.isEmpty()) return
        views.setOnClickPendingIntent(
            view,
            AstutWidget.openApp(
                on.context, AstutWidget.CODE_FIVE + i, "five.home", card.id, AstutWidget.PLACE_TODAY,
            ),
        )
    }

    /// How a card still to read, or read, stands among the others.
    private class Dress(card: WidgetCard, knobs: Knobs) {
        val fill = if (card.read) card.color else Shades.faded(card.color, knobs.waiting / 100)
        val ring = if (card.read) 0 else Shades.faded(card.color, 0.8f)
        val ink = if (card.read) card.ink else Shades.CREAM
    }

    private companion object {
        /// A tile's mark, as the layout has it.
        const val MARK = 25f

        val TILES = intArrayOf(R.id.five_tile_0, R.id.five_tile_1, R.id.five_tile_2, R.id.five_tile_3, R.id.five_tile_4)
        val FILLS = intArrayOf(R.id.five_fill_0, R.id.five_fill_1, R.id.five_fill_2, R.id.five_fill_3, R.id.five_fill_4)
        val RINGS = intArrayOf(R.id.five_ring_0, R.id.five_ring_1, R.id.five_ring_2, R.id.five_ring_3, R.id.five_ring_4)
        val BOXES = intArrayOf(R.id.five_box_0, R.id.five_box_1, R.id.five_box_2, R.id.five_box_3, R.id.five_box_4)
        val MARKS = intArrayOf(R.id.five_mark_0, R.id.five_mark_1, R.id.five_mark_2, R.id.five_mark_3, R.id.five_mark_4)
        val CHECKS = intArrayOf(R.id.five_check_0, R.id.five_check_1, R.id.five_check_2, R.id.five_check_3, R.id.five_check_4)
        val ROWS = intArrayOf(R.id.five_row_0, R.id.five_row_1, R.id.five_row_2, R.id.five_row_3, R.id.five_row_4)
    }
}

/// How the five stand one above the other: every question whole, as large as
/// the widget holds the five of them, and a row taller than the others only
/// when its question asks for it.
internal class RowsPlan(val step: Way, val rows: List<Row>) {
    class Way(
        val edge: Float,
        val head: Boolean = true,
        /// The room under the head, inside a row over and beside its words,
        /// and between one row and the next.
        val under: Float = 10f,
        val pad: Float = 8f,
        val side: Float = 12f,
        val gap: Float = 6f,
        val least: Float,
        /// A card already read gives up its question and keeps its subject.
        val named: Boolean = false,
    )

    class Row(val words: Setting?, val tall: Float)

    companion object {
        const val MARK = 18f
        const val GAP = 9f

        fun of(
            type: Typeset, cards: List<WidgetCard>, width: Float, height: Float, head: Float, knobs: Knobs,
        ): RowsPlan {
            val near = min(Step.MARGIN, knobs.edge)
            val steps = listOf(
                Way(Step.MARGIN, least = max(13.5f, knobs.least)),
                Way(near, under = 8f, pad = 6f, side = 10f, gap = 5f, least = knobs.least),
                Way(near, under = 8f, pad = 6f, side = 10f, gap = 5f, least = knobs.least, named = true),
                Way(
                    min(near, 9f), head = false, pad = 5f, side = 9f, gap = 4f, least = knobs.least,
                    named = true,
                ),
            )
            val air = knobs.air / 100
            // The room the rows share, and the width a card's words have.
            fun all(step: Way) = height - 2 * step.edge - step.gap * max(0, cards.size - 1) -
                (if (step.head) Sheet.tall(head) + step.under else 0f)
            fun wide(card: WidgetCard, step: Way) =
                width - 2 * step.edge - 2 * step.side - MARK - GAP - (if (card.read) 15 + GAP else 0f)
            for (step in steps) {
                var at = max(knobs.tile, step.least)
                while (true) {
                    val rows = ArrayList<Row>()
                    for (card in cards) {
                        if (step.named && card.read) {
                            rows += Row(null, MARK + 2 * step.pad)
                            continue
                        }
                        val lines = type.lines(card.question, at, wide(card, step) - 1) ?: break
                        val words = Setting(card.question, lines, at, at * air, true)
                        rows += Row(words, max(MARK, words.height) + 2 * step.pad)
                    }
                    if (rows.size == cards.size && rows.map { it.tall }.sum() <= all(step) + 0.01f) {
                        return RowsPlan(step, shared(rows, all(step)))
                    }
                    if (at <= step.least) break
                    at = max(step.least, at - 0.5f)
                }
            }
            // Not even so, on a widget made narrow: each card by its subject,
            // and no question cut short.
            val step = steps[2]
            return RowsPlan(step, shared(cards.map { Row(null, MARK + 2 * step.pad) }, all(step)))
        }

        /// [rows] as tall as each other as far as they can be: the room over
        /// what they need goes to the shortest first.
        private fun shared(rows: List<Row>, all: Float): List<Row> {
            var level = all / max(1, rows.size)
            // The rows taller than the level keep their height, and the
            // others share what is left; a few rounds settle it, there being
            // five.
            for (round in rows.indices) {
                val over = rows.filter { it.tall > level }
                val under = rows.size - over.size
                if (under == 0) break
                level = (all - over.map { it.tall }.sum()) / under
            }
            return rows.map { Row(it.words, max(it.tall, level)) }
        }
    }
}
