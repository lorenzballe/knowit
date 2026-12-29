package com.astuto.app

import android.content.Context
import android.graphics.Typeface
import android.icu.text.BreakIterator
import android.os.Build
import android.text.TextPaint
import kotlin.math.max
import kotlin.math.min

/// The app's two faces, as Flutter packs them, with the axes set the way the
/// app sets them.
///
/// A widget is drawn by the launcher, and a launcher cannot load an app's
/// typefaces: Android leaves them out of what a widget's layout may ask for.
/// So the words are set here, in the app, and handed over as a picture
/// ([Sheet]). Android 7 cannot set a variable font's axes and Fraunces opens
/// at its blackest, so there the phone's own serif and sans stand in.
internal object Faces {
    private const val DISPLAY = "flutter_assets/assets/fonts/Fraunces.ttf"
    private const val TEXT = "flutter_assets/assets/fonts/Figtree.ttf"

    private val files = HashMap<String, Typeface?>()
    private val made = HashMap<String, TextPaint>()

    /// The display face, for the questions and the numerals. [tracking] is
    /// in dp, the app's own for a question unless said otherwise.
    fun display(context: Context, size: Float, tracking: Float = Typeset.tracking(size)): TextPaint {
        val optical = min(max(size, 9f), 144f)
        return paint(
            context, DISPLAY, "'wght' 600, 'opsz' $optical, 'SOFT' 30, 'WONK' 0", size, tracking,
        ) { Typeface.create(Typeface.SERIF, Typeface.BOLD) }
    }

    /// The text face, for the small rows.
    fun text(context: Context, size: Float): TextPaint =
        paint(context, TEXT, "'wght' 600", size, 0f) {
            Typeface.create("sans-serif-medium", Typeface.NORMAL)
        }

    @Synchronized
    private fun paint(
        context: Context,
        file: String,
        axes: String,
        size: Float,
        tracking: Float,
        instead: () -> Typeface,
    ): TextPaint {
        val key = "$file $size $tracking"
        val paint = made.getOrPut(key) {
            TextPaint(TextPaint.ANTI_ALIAS_FLAG).apply {
                // Set to a hair, so that a line is as wide as it was measured
                // whatever the screen's own scale.
                isSubpixelText = true
                isLinearText = true
                textSize = size
                letterSpacing = tracking / size
                val face = load(context, file)
                typeface = face ?: instead()
                if (face != null) fontVariationSettings = axes
            }
        }
        // A copy, so that whoever draws with it may colour it.
        return TextPaint(paint)
    }

    private fun load(context: Context, file: String): Typeface? = files.getOrPut(file) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            null
        } else {
            try {
                Typeface.Builder(context.assets, file).setWeight(600).build()
            } catch (e: RuntimeException) {
                null
            }
        }
    }
}

/// A question in the display face, broken into the lines it is drawn in: what
/// was measured is what stands on the widget.
internal class Setting(
    val text: String,
    val lines: List<String>,
    val size: Float,
    /// The height of a line.
    val pitch: Float,
    /// Whether all of it stands.
    val whole: Boolean,
) {
    val height: Float get() = lines.size * pitch
}

/// Sets a question as large as its room takes, as the app's cards do
/// (lib/widgets/scaled_text.dart), and never cuts one that can stand whole.
/// The same measures as the iPhone's (AstutWidgetViews.swift).
internal class Typeset(private val context: Context) {
    /// The lines [text] breaks into at [size], or null where a word of it is
    /// wider than the line and would be broken in the middle. A word in two
    /// parts, "well-tuned" or "8-inch", is kept on one line where it can be,
    /// unless [splitting] says the room is worth more.
    fun lines(text: String, size: Float, width: Float, splitting: Boolean = false): List<String>? {
        val paint = Faces.display(context, size)
        val breaks = BreakIterator.getLineInstance()
        breaks.setText(text)
        val out = ArrayList<String>()
        var start = 0
        while (start < text.length) {
            // As far as the line reaches, and as far as it does without
            // ending in the middle of a word.
            var end = start
            var clean = start
            var next = breaks.following(start)
            while (next != BreakIterator.DONE &&
                paint.measureText(text.substring(start, next).trimEnd()) <= width
            ) {
                end = next
                if (next == text.length || text[next - 1] != '-') clean = next
                next = breaks.following(next)
            }
            if (end == start) return null
            if (!splitting && clean > start) end = clean
            out += text.substring(start, end).trim()
            start = end
        }
        return out
    }

    /// [text] at the largest size, from [most] down to [least], at which all
    /// of it stands in [width] by [height]; null where none does. [air] is
    /// the height of a line to its size.
    fun fit(
        text: String, width: Float, height: Float, most: Float, least: Float, air: Float,
    ): Setting? {
        if (width <= 20 || height <= 8 || text.isEmpty()) return null
        var size = max(most, least)
        while (true) {
            val pitch = size * air
            if (pitch <= height) {
                val lines = lines(text, size, width - 1)
                if (lines != null && lines.size * pitch <= height + 0.01f) {
                    return Setting(text, lines, size, pitch, true)
                }
            }
            if (size <= least) return null
            size = max(least, size - 0.5f)
        }
    }

    /// As much of [text] as stands in [width] by [height] at [size]: all of
    /// it, if breaking a word at its hyphen is enough, or else up to a whole
    /// word that can end a line, never "…of the…".
    fun cut(text: String, width: Float, height: Float, size: Float, air: Float): Setting {
        val pitch = size * air
        val most = max(1, ((height + 0.01f) / pitch).toInt())
        val all = lines(text, size, width - 1, splitting = true)
        if (all != null && all.size <= most) return Setting(text, all, size, pitch, true)
        val words = text.split(" ").filter { it.isNotEmpty() }.toMutableList()
        while (words.size > 1) {
            words.removeAt(words.size - 1)
            while (words.size > 1 && words.last().lowercase() in loose) words.removeAt(words.size - 1)
            val kept = words.joinToString(" ").trim { it in " ,;:.–—-(“\"'" }
            val lines = lines("$kept…", size, width - 1, splitting = true)
            if (lines != null && lines.size <= most) return Setting(text, lines, size, pitch, false)
        }
        return Setting(text, (all ?: listOf(text)).take(most), size, pitch, false)
    }

    /// The first of the two that can be done: whole, or cut at [least].
    fun set(
        text: String, width: Float, height: Float, most: Float, least: Float, air: Float,
    ): Setting = fit(text, width, height, most, least, air) ?: cut(text, width, height, least, air)

    companion object {
        /// The app's own tracking (lib/widgets/pill_card.dart) from the
        /// least size a card there is set at; under it, less and less, or
        /// small letters clot.
        fun tracking(size: Float): Float =
            if (size >= 21) -0.4f - 0.028f * size else -0.15f - 0.093f * max(0f, size - 12)

        /// Words that leave a sentence hanging when they end it.
        private val loose = setOf(
            "a", "an", "the", "of", "to", "in", "on", "at", "by", "for", "from", "with", "and",
            "or", "but", "is", "are", "was", "were", "its", "it", "his", "her", "their", "that",
            "than", "as", "into", "so", "if", "who", "which", "what", "when", "how", "why", "does",
            "do", "did", "can", "could", "would", "will", "every", "each", "one", "two", "no",
            "not", "just", "only",
        )
    }
}
