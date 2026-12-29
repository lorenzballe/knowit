package com.astuto.app

/// The subjects' marks, by the name the bank files them under. Made by
/// tool/widget_marks.py from lib/data/subject_icons.dart, with the drawings
/// themselves (res/drawable/mark_*.xml).
internal object Marks {
    /// The drawing of [subject], white, or 0 for one this build has none of.
    fun of(subject: String): Int = when (subject) {
        "Thinking" -> R.drawable.mark_thinking
        "Economics" -> R.drawable.mark_economics
        "Sport" -> R.drawable.mark_sport
        "Nature" -> R.drawable.mark_nature
        "Science" -> R.drawable.mark_science
        "Maths" -> R.drawable.mark_maths
        "Language" -> R.drawable.mark_language
        "Technology" -> R.drawable.mark_technology
        "Space" -> R.drawable.mark_space
        "Philosophy" -> R.drawable.mark_philosophy
        "Cinema" -> R.drawable.mark_cinema
        "Psychology" -> R.drawable.mark_psychology
        "Music" -> R.drawable.mark_music
        "Weird facts" -> R.drawable.mark_weird_facts
        "Art" -> R.drawable.mark_art
        "Pop culture" -> R.drawable.mark_pop_culture
        "Human body" -> R.drawable.mark_human_body
        "Medicine" -> R.drawable.mark_medicine
        "Food" -> R.drawable.mark_food
        "History" -> R.drawable.mark_history
        "Life" -> R.drawable.mark_life
        else -> 0
    }
}
