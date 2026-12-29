package com.astuto.app

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.RectF
import android.text.TextPaint
import kotlin.math.ceil
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt

/// A see-through sheet as large as a widget, or as a part of one, that its
/// words and marks are drawn on, in dp, and handed to the launcher as a
/// picture: a launcher cannot load the app's typefaces ([Faces]).
///
/// One look, the app's: a card on a widget is the app's card, its subject's
/// mark and name over the question, the question in the display face on the
/// subject's colour. The dark widgets open on the same row, so all of them
/// line up beside each other.
internal class Sheet(
    private val context: Context,
    val width: Float,
    val height: Float,
    /// How many pixels a dp is drawn with.
    scale: Float,
) {
    val picture: Bitmap = Bitmap.createBitmap(
        max(1, ceil(width * scale).toInt()),
        max(1, ceil(height * scale).toInt()),
        Bitmap.Config.ARGB_8888,
    ).apply { density = (scale * 160).roundToInt() }

    private val canvas = Canvas(picture).apply { scale(scale, scale) }
    private val brush = Paint(Paint.ANTI_ALIAS_FLAG)

    /// [text] on one line, its box [tall] dp high at [y], from [x].
    fun line(text: String, x: Float, y: Float, tall: Float, paint: TextPaint, color: Int) {
        val m = paint.fontMetrics
        paint.color = color
        canvas.drawText(text, x, y + (tall - (m.descent - m.ascent)) / 2 - m.ascent, paint)
    }

    /// A set question, line by line.
    fun words(set: Setting, x: Float, y: Float, color: Int) {
        val paint = Faces.display(context, set.size)
        set.lines.forEachIndexed { i, line -> line(line, x, y + i * set.pitch, set.pitch, paint, color) }
    }

    /// One of the app's drawings, [size] dp a side.
    fun mark(drawing: Int, x: Float, y: Float, size: Float, color: Int) {
        val mark = (if (drawing == 0) null else context.getDrawable(drawing)?.mutate()) ?: return
        mark.setTint(color)
        mark.setBounds(0, 0, GRID, GRID)
        canvas.save()
        canvas.translate(x, y)
        canvas.scale(size / GRID, size / GRID)
        mark.draw(canvas)
        canvas.restore()
    }

    /// The row every widget opens on: a mark and a name, and what stands at
    /// its end, the first of [ends] that leaves the name whole.
    fun head(
        mark: Int,
        name: String,
        size: Float,
        x: Float,
        y: Float,
        width: Float,
        color: Int,
        markColor: Int = color,
        ends: List<String> = emptyList(),
        endColor: Int = 0,
    ) {
        val tall = tall(size)
        // The drawings keep a little air at their left: taken off, the mark
        // stands over the question's first letter.
        mark(mark, x - 1.5f, y, tall, markColor)
        val start = if (mark == 0) 0f else tall + 4.5f
        val face = Faces.text(context, size)
        val named = start + face.measureText(name)
        val end = ends.firstOrNull { named + 12 + face.measureText(it) <= width } ?: ends.lastOrNull()
        var room = width - start
        if (end != null) {
            val wide = face.measureText(end)
            line(end, x + width - wide, y, tall, Faces.text(context, size), endColor)
            room -= wide + 8
        }
        name(name, size, x + start, y, tall, room, color)
    }

    /// A name on one line, a little smaller where it is wider than [room],
    /// and cut only past that.
    fun name(
        name: String, size: Float, x: Float, y: Float, tall: Float, room: Float, color: Int,
    ) {
        val wide = Faces.text(context, size).measureText(name)
        val fitted = if (wide <= room) size else max(size * SMALLER, size * room / wide)
        val paint = Faces.text(context, fitted)
        var shown = name
        while (shown.length > 1 && paint.measureText(shown) > room + 0.5f) {
            shown = shown.dropLast(2).trimEnd() + "…"
        }
        line(shown, x, y, tall, paint, color)
    }

    /// A card: its subject over its question, as large as the room takes,
    /// and a line at the foot when the question leaves it the room.
    fun card(
        card: WidgetCard, plan: Plan, knobs: Knobs, foot: Foot? = null, mark: Int = Marks.of(card.subject),
    ) {
        val step = plan.step
        val ink = if (card.hard) Shades.CREAM else card.ink
        var y = step.edge
        if (step.head && knobs.head > 0) {
            head(
                mark, card.topic.ifEmpty { "Astute" }, knobs.head,
                step.edge, y, plan.across,
                if (card.hard) card.color else Shades.quiet(ink, 0.72f, knobs.print),
            )
            y += tall(knobs.head) + step.gap
        }
        // One part of the room left over above, two below, where the eye
        // lands on a page.
        words(plan.words, step.edge, y + max(0f, plan.down - plan.words.height) * 0.33f, ink)
        if (foot != null && step.foot && knobs.foot > 0) {
            foot(foot, step.edge, height - step.edge - knobs.foot - 3, plan.across, ink, knobs)
        }
    }

    /// The foot itself: the streak, the day done, or where the card is from,
    /// and at its end the day's five.
    private fun foot(foot: Foot, x: Float, y: Float, width: Float, ink: Int, knobs: Knobs) {
        val quiet = Shades.quiet(ink, 0.72f, knobs.print)
        val tall = knobs.foot + 3
        val mark = knobs.foot + 2
        val start = if (foot.mark != 0) mark + 2.5f else 0f
        var room = width - start
        if (width > 210) {
            if (knobs.footEnd == 1 && foot.dots.isNotEmpty()) {
                val wide = foot.dots.size * (DOT + 5) - 5
                foot.dots.forEachIndexed { i, read ->
                    dot(x + width - wide + i * (DOT + 5), y + (tall - DOT) / 2, DOT, read, quiet, 1.4f)
                }
                room -= wide + 8
            } else if (knobs.footEnd == 2) {
                val size = knobs.foot + 1.5f
                val paint = Faces.display(context, size)
                val wide = paint.measureText("Astute")
                line("Astute", x + width - wide, y, tall, paint, quiet)
                room -= wide + 8
            }
        }
        // Left out, rather than cut, where the row is too narrow for it.
        if (Faces.text(context, knobs.foot).measureText(foot.text) * SMALLER > room) return
        if (foot.mark != 0) mark(foot.mark, x - 1.5f, y + 0.5f, mark, quiet)
        name(foot.text, knobs.foot, x + start, y, tall, room, quiet)
    }

    /// A day's initial, under its dot, in the middle of [x].
    fun initial(text: String, x: Float, y: Float, alpha: Float) {
        val paint = Faces.text(context, 10.5f)
        line(text, x - paint.measureText(text) / 2, y, 13f, paint, Shades.faded(Shades.CREAM, alpha))
    }

    /// A dot [size] dp across, full or a ring.
    fun dot(x: Float, y: Float, size: Float, full: Boolean, color: Int, stroke: Float) {
        brush.color = color
        brush.style = if (full) Paint.Style.FILL else Paint.Style.STROKE
        brush.strokeWidth = stroke
        canvas.drawCircle(
            x + size / 2, y + size / 2, if (full) size / 2 else (size - stroke) / 2, brush,
        )
    }

    /// A tile with round corners, filled, and ringed inside its edge.
    fun tile(x: Float, y: Float, width: Float, height: Float, corner: Float, fill: Int, ring: Int) {
        val box = RectF(x, y, x + width, y + height)
        brush.color = fill
        brush.style = Paint.Style.FILL
        canvas.drawRoundRect(box, corner, corner, brush)
        if (ring == 0) return
        box.inset(RING / 2, RING / 2)
        brush.color = ring
        brush.style = Paint.Style.STROKE
        brush.strokeWidth = RING
        canvas.drawRoundRect(box, corner - RING / 2, corner - RING / 2, brush)
    }

    /// A line in the display face as large as [most] and no wider than
    /// [room], in the middle of the [tall] dp under [y]: the streak's
    /// numeral.
    fun numeral(text: String, x: Float, y: Float, tall: Float, room: Float, most: Float, color: Int) {
        val wide = Faces.display(context, most, -2f).measureText(text)
        val size = min(most, most * room / max(wide, 1f))
        line(text, x, y, tall, Faces.display(context, size, -2f), color)
    }

    companion object {
        /// The grid the app's marks are drawn on.
        private const val GRID = 24
        private const val DOT = 8f
        private const val RING = 1.6f

        /// How much smaller a small print may be set to stand on its row.
        private const val SMALLER = 0.7f

        /// The height of a head whose name is [size].
        fun tall(size: Float): Float = if (size > 0) size + 3 else 0f
    }
}
