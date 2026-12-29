package com.astuto.app

import org.json.JSONException
import org.json.JSONObject

/// The widgets' own numbers, which the server can move without a build
/// (`widget.*` in the remote document; docs/REMOTE.md). The app hands over
/// the ones in force with everything else; these are the build's, for a
/// widget the app has not spoken to yet, and the iPhone's are the same
/// (ios/AstutWidget/AstutWidgetViews.swift).
internal data class Knobs(
    /// How large a question may be set, in dp: on a card that fills a small
    /// widget, a medium one and a large one, and on a card among others.
    val small: Float = 21f,
    val medium: Float = 26f,
    val large: Float = 38f,
    val tile: Float = 18f,
    /// And how small, before it is cut: under this it ends on a whole word.
    val least: Float = 12f,
    /// The height of a line, in hundredths of its size.
    val air: Float = 108f,
    /// How near the widget's edge a long question may come, in dp.
    val edge: Float = 12f,
    /// The size of the subject's name, in dp; 0 leaves the row out.
    val head: Float = 13f,
    /// The size of the line at the foot, in dp; 0 leaves it out.
    val foot: Float = 12f,
    /// What the foot ends on: 0 nothing, 1 the five as dots, 2 the app's
    /// name.
    val footEnd: Int = 1,
    /// How strong the colour of a card still to read is, in hundredths.
    val waiting: Float = 20f,
    /// How strong the small prints in white are, in hundredths: the cards'
    /// own number in the app (`cards.smallPrint`).
    val print: Float = 95f,
    /// The hours from one turn of Explore's cards to the next.
    val hours: Int = 3,
    /// Whether the card widget turns to Explore's cards once the five are
    /// read.
    val explore: Boolean = true,
) {
    companion object {
        /// As the app hands them over: a JSON object of whole numbers. One
        /// left out, or past what a widget can be drawn with, keeps the
        /// build's.
        fun of(json: String): Knobs {
            val given = try {
                JSONObject(json)
            } catch (e: JSONException) {
                return Knobs()
            }
            fun number(name: String, build: Float, least: Int, most: Int): Float {
                val n = given.optDouble(name)
                return if (n >= least && n <= most) n.toFloat() else build
            }
            val own = Knobs()
            return Knobs(
                small = number("small", own.small, 12, 40),
                medium = number("medium", own.medium, 12, 48),
                large = number("large", own.large, 12, 64),
                tile = number("tile", own.tile, 11, 32),
                least = number("least", own.least, 10, 20),
                air = number("air", own.air, 95, 140),
                edge = number("edge", own.edge, 6, 24),
                head = number("head", own.head, 0, 20),
                foot = number("foot", own.foot, 0, 18),
                footEnd = number("footEnd", own.footEnd.toFloat(), 0, 2).toInt(),
                waiting = number("waiting", own.waiting, 0, 100),
                print = number("print", own.print, 40, 100),
                hours = number("hours", own.hours.toFloat(), 1, 24).toInt(),
                explore = number("explore", 1f, 0, 1) == 1f,
            )
        }
    }
}
