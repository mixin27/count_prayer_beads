package dev.mixin27.beads.widget

import java.time.LocalDate
import org.json.JSONObject

/**
 * What the app last published for the widgets (see
 * lib/features/widgets/domain/widget_snapshot.dart). The app is the only
 * writer; the widget reads it and corrects the day-based numbers when it is
 * shown on a later day without the app having run.
 */
data class WidgetSnapshot(
    val counterId: Int,
    val name: String,
    val count: Int,
    val target: Int,
    val rounds: Int,
    val today: Int,
    val streak: Int,
    val routineStep: Int?,
    val routineOf: Int?,
) {
    val progress: Float
        get() = if (target > 0) (count.toFloat() / target).coerceIn(0f, 1f) else 0f

    companion object {
        const val STORAGE_KEY = "beads_snapshot"

        fun parse(json: String?, today: LocalDate = LocalDate.now()): WidgetSnapshot? {
            if (json.isNullOrEmpty()) return null
            return try {
                val o = JSONObject(json)
                val day = o.getString("day")
                val lastDay = o.optString("lastDay").takeIf { it.isNotEmpty() && it != "null" }
                val isToday = day == today.toString()
                // A streak survives only while its last day is today or yesterday.
                val streakAlive = lastDay != null &&
                    (lastDay == today.toString() || lastDay == today.minusDays(1).toString())
                val routine = o.optJSONObject("routine")
                WidgetSnapshot(
                    counterId = o.getInt("counterId"),
                    name = o.getString("name"),
                    count = o.getInt("count"),
                    target = o.getInt("target"),
                    rounds = o.getInt("rounds"),
                    today = if (isToday) o.getInt("today") else 0,
                    streak = if (streakAlive) o.getInt("streak") else 0,
                    routineStep = routine?.getInt("step"),
                    routineOf = routine?.getInt("of"),
                )
            } catch (e: Exception) {
                null
            }
        }
    }
}
