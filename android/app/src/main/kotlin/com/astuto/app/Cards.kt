package com.astuto.app

import android.content.Context
import android.content.SharedPreferences
import android.graphics.Color
import org.json.JSONArray
import org.json.JSONException
import org.json.JSONObject
import java.text.ParseException
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale
import kotlin.math.max
import kotlin.math.roundToInt

/// The colours the widgets are drawn in that are not a card's own.
internal object Shades {
    const val WHITE = 0xFFFFFFFF.toInt()

    /// The app's paper at night, a shade off black so a widget reads as a
    /// thing on the screen rather than a hole in it.
    const val NIGHT = 0xFF141416.toInt()

    /// The app's cream: its ink on the dark ground.
    const val CREAM = 0xFFF2F1EC.toInt()

    /// The ground of a hard card, which wears its colour as a ring
    /// (lib/widgets/hard_ring.dart).
    const val HARD = 0xFF0B0B0D.toInt()

    /// The streak's flame, as in the app.
    const val FLAME = 0xFFFF7A1A.toInt()

    /// [color] at [alpha] of itself.
    fun faded(color: Int, alpha: Float): Int =
        (color and 0x00FFFFFF) or ((alpha * 255).roundToInt() shl 24)

    /// [ink] a step quieter, for the small prints, as the app has them
    /// (lib/widgets/small_print.dart): a dark ink may fade to [alpha]; white
    /// has nothing to spare and keeps [print] hundredths of itself.
    fun quiet(ink: Int, alpha: Float, print: Float): Int =
        faded(ink, if (Color.luminance(ink) > 0.97f) max(alpha, print / 100) else alpha)

    /// "#RRGGBB" as the app writes it, or [fallback] when it did not.
    fun parse(hex: String, fallback: Int): Int {
        val s = hex.trim()
        if (s.length != 7 || !s.startsWith("#")) return fallback
        return try {
            Color.parseColor(s)
        } catch (e: IllegalArgumentException) {
            fallback
        }
    }
}

/// A card as the app hands it over.
internal class WidgetCard(
    /// The card, by id, which is what a tap on it opens.
    val id: String = "",
    /// Its subject's name in the reader's language.
    val topic: String = "",
    /// And the one the bank files it under, which finds its mark.
    val subject: String = "",
    /// Its subject's colour, and the ink that reads on it.
    val color: Int = Shades.NIGHT,
    val ink: Int = Shades.WHITE,
    val question: String = "",
    /// A hard card, dark and ringed in its colour, as the app draws one.
    val hard: Boolean = false,
    val read: Boolean = false,
) {
    /// What it stands on.
    val ground: Int get() = if (hard) Shades.HARD else color

    companion object {
        /// A JSON list of cards, as the app writes them.
        fun list(json: String): List<WidgetCard> = try {
            val list = JSONArray(json)
            List(list.length()) { of(list.getJSONObject(it)) }.filter { it.question.isNotEmpty() }
        } catch (e: JSONException) {
            emptyList()
        }

        private fun of(card: JSONObject): WidgetCard {
            val topic = card.optString("topic", "")
            return WidgetCard(
                id = card.optString("id", ""),
                topic = topic,
                // A version that handed over one name meant the bank's.
                subject = card.optString("subject", "").ifEmpty { topic },
                color = Shades.parse(card.optString("color", ""), Shades.NIGHT),
                ink = Shades.parse(card.optString("ink", ""), Shades.WHITE),
                question = card.optString("question", ""),
                hard = card.optBoolean("hard", false),
                read = card.optBoolean("read", false),
            )
        }
    }
}

/// What the app handed over (`AppState.homeWidgetData`), read back for the
/// day it is.
///
/// Everything was written down the last time the app ran, today's cards and
/// those of each of the next fourteen mornings, so the widgets turn over at
/// midnight whether or not the app is opened.
internal class Snapshot(
    private val prefs: SharedPreferences,
    private val now: Calendar = Calendar.getInstance(),
) {
    constructor(context: Context) : this(
        context.getSharedPreferences(AstutWidget.PREFS, Context.MODE_PRIVATE),
    )

    /// The day it was written on; empty before the app has ever run.
    private val date = text("date")
    val known: Boolean get() = date.isNotEmpty()

    private val today = key(now.time)

    /// Whole days since then.
    private val gap = max(0, daysBetween(date, today))

    /// The day whose cards are shown: today's own, for as long as the app
    /// dealt ahead. For a reader away longer than that it goes round the
    /// same mornings again, so the question still changes with the day.
    private val page: String = if (gap <= AHEAD) today else key(later(date, gap % (AHEAD + 1)))

    val knobs = Knobs.of(text("knobs"))

    fun text(key: String): String = prefs.getString(key, null) ?: ""

    /// Whether the five of today are read. What was read is only known for
    /// the day the app last saw.
    val done: Boolean get() = gap == 0 && prefs.getBoolean("done", false)

    /// Today's next card to read, or the one this morning opens on.
    val card: WidgetCard
        get() {
            val own = gap == 0
            fun line(key: String, ahead: String) =
                if (own) text(key) else text("${ahead}_$page").ifEmpty { text(key) }
            val topic = line("topic", "aheadTopic")
            return WidgetCard(
                id = line("cardId", "aheadId"),
                topic = topic,
                subject = line("subject", "aheadSubject").ifEmpty { topic },
                color = Shades.parse(line("color", "aheadColor"), Shades.NIGHT),
                ink = Shades.parse(line("ink", "aheadInk"), Shades.WHITE),
                question = line("question", "ahead"),
                hard = if (own) prefs.getBoolean("hard", false) else text("aheadHard_$page") == "1",
            )
        }

    /// The day's five, read or not; none once past the last morning dealt.
    val five: List<WidgetCard>
        get() = WidgetCard.list(text(if (gap == 0) "fiveJson" else "fiveAhead_$today"))

    /// How far today's five have got, said in full.
    val fiveLine: String
        get() {
            if (gap > 0) return text("fiveWaiting")
            val cards = five
            return text(if (cards.isNotEmpty() && cards.all { it.read }) "fiveDone" else "fiveReadText")
        }

    /// The day's cards from Explore, less the ones the reader has read.
    val explore: List<WidgetCard> get() = WidgetCard.list(text("shelf_$page"))

    /// Which turn of the day it is: Explore's cards move on every so many
    /// hours by the clock, so a widget showing them is not the same all day.
    val turn: Int get() = now.get(Calendar.HOUR_OF_DAY) / knobs.hours

    /// The days in a row. A streak stands while the reader's freezes cover
    /// the days since, as the app counts it, and is asked for again after.
    val streak: Int
        get() {
            val days = prefs.getInt("streak", 0)
            if (gap == 0) return days
            val until = text("streakUntil")
            val stands = if (until.isEmpty()) {
                gap == 1 && prefs.getBoolean("done", false)
            } else {
                today <= until
            }
            return if (stands) days else 0
        }

    /// The last seven days, oldest first, read through or not, and each
    /// day's initial. The week rolls on by itself: each new day pushes the
    /// oldest out and comes in open. Empty before the app has said it.
    val week: List<Pair<Boolean, String>>
        get() {
            val done = text("weekDone").map { it == '1' }
            val labels = try {
                val list = JSONArray(text("weekLabels"))
                List(list.length()) { list.optString(it, "") }
            } catch (e: JSONException) {
                emptyList()
            }
            if (done.size != 7 || labels.size != 7) return emptyList()
            return List(7) { (done.getOrElse(it + gap) { false }) to labels[(it + gap) % 7] }
        }

    companion object {
        /// How many mornings the app deals ahead.
        private const val AHEAD = 14

        private fun format() = SimpleDateFormat("yyyy-MM-dd", Locale.US)

        fun key(day: Date): String = format().format(day)

        /// The day [days] after [from].
        private fun later(from: String, days: Int): Date {
            val at = Calendar.getInstance()
            try {
                at.time = format().parse(from) ?: Date()
            } catch (e: ParseException) {
                return Date()
            }
            at.add(Calendar.DAY_OF_YEAR, days)
            return at.time
        }

        /// Whole days from one date to another. Rounded, not cut: the day the
        /// clocks go forward is 23 hours long, and still a day.
        fun daysBetween(from: String, to: String): Int {
            if (from.isEmpty()) return 0
            return try {
                val a = format().parse(from)?.time ?: return 0
                val b = format().parse(to)?.time ?: return 0
                ((b - a) / 86_400_000.0).roundToInt()
            } catch (e: ParseException) {
                0
            }
        }
    }
}

/// How large a question may be set, by the room its widget has: the
/// launcher may give one any size.
internal fun Knobs.most(width: Float, height: Float): Float {
    val room = width * height
    return when {
        room < 36_000 -> small
        room < 92_000 -> medium
        else -> large
    }
}

/// One way of laying a card out. They are tried in order, and the first that
/// holds the question whole is the one drawn, so what is decoration makes
/// room before a word is lost.
internal class Step(
    val edge: Float,
    val head: Boolean = true,
    val foot: Boolean = false,
    /// How small the question may get before the next way is tried.
    val least: Float,
) {
    /// The room between the head and the question.
    val gap: Float get() = if (edge <= 12) 6f else 8f

    companion object {
        /// The margin a widget keeps, in dp.
        const val MARGIN = 16f

        /// For a card that fills its widget.
        fun card(most: Float, knobs: Knobs): List<Step> {
            val near = minOf(MARGIN, knobs.edge)
            return listOf(
                Step(MARGIN, foot = true, least = max(knobs.least, most * 0.7f)),
                Step(MARGIN, least = max(knobs.least, most * 0.62f)),
                Step(near, least = knobs.least),
                Step(near, head = false, least = knobs.least),
            )
        }

        /// For a card among others.
        fun tile(knobs: Knobs): List<Step> = listOf(
            Step(12f, least = max(knobs.least, knobs.tile * 0.75f)),
            Step(10f, least = knobs.least),
            Step(10f, head = false, least = knobs.least),
        )
    }
}

/// How a card came to be laid out.
internal class Plan(
    val step: Step,
    val words: Setting,
    /// The room between the head and the foot, across and down.
    val across: Float,
    val down: Float,
) {
    companion object {
        fun of(
            type: Typeset,
            question: String,
            width: Float,
            height: Float,
            most: Float,
            steps: List<Step>,
            knobs: Knobs,
        ): Plan {
            val air = knobs.air / 100
            fun across(step: Step) = width - 2 * step.edge
            fun down(step: Step) = height - 2 * step.edge -
                (if (step.head && knobs.head > 0) Sheet.tall(knobs.head) + step.gap else 0f) -
                (if (step.foot && knobs.foot > 0) knobs.foot + 3 + 7 else 0f)
            for (step in steps) {
                val words = type.fit(question, across(step), down(step), most, step.least, air)
                if (words != null) return Plan(step, words, across(step), down(step))
            }
            val last = steps.last()
            return Plan(
                last, type.cut(question, across(last), down(last), last.least, air),
                across(last), down(last),
            )
        }
    }
}

/// The line at a card's foot.
internal class Foot(
    val text: String,
    /// The icon before it, a drawing of the app's, or 0.
    val mark: Int = 0,
    /// The day's five, read or not, for the end of the line; empty for none.
    val dots: List<Boolean> = emptyList(),
)
