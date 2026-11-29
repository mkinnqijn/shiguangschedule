package com.xingheyuzhuan.shiguangschedule.service

import com.xingheyuzhuan.shiguangschedule.data.db.main.Course
import kotlinx.datetime.LocalDateTime
import kotlinx.datetime.TimeZone
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull
import kotlin.time.Instant

class IosCourseReminderTest {
    private val course = Course(
        id = "fixture", courseTableId = "table", name = "数学", teacher = "",
        position = "", day = 1, startSection = 1, endSection = 2,
        customStartTime = null, customEndTime = null, colorInt = 0
    )

    @Test
    fun earlyReminderCrossesMidnightAndReplansInDifferentTimeZones() {
        val start = LocalDateTime.parse("2026-11-30T00:05")
        val now = Instant.parse("2026-11-29T00:00:00Z")
        assertEquals(
            Instant.parse("2026-11-29T15:50:00Z"),
            courseReminder(course, start, 15, now, TimeZone.of("Asia/Shanghai"))?.fireAt
        )
        assertEquals(
            Instant.parse("2026-11-29T23:50:00Z"),
            courseReminder(course, start, 15, now, TimeZone.UTC)?.fireAt
        )
    }

    @Test
    fun earliestFutureRequestsFitBudgetReservedForOtherNotifications() {
        val zone = TimeZone.UTC
        val now = Instant.parse("2026-11-29T00:00:00Z")
        val start = LocalDateTime.parse("2026-11-29T01:00")
        assertNull(courseReminder(course, start, 60, now, zone))

        val reminders = (0 until 70).map { index ->
            courseReminder(course.copy(id = "course-$index"), start, index % 50, now, zone)!!
        }.reversed()
        val selected = takePendingCourseReminders(reminders, otherPendingCount = 3)
        assertEquals(61, selected.size)
        assertEquals(reminders.minOf { it.fireAt }, selected.first().fireAt)
        assertEquals(emptyList(), takePendingCourseReminders(reminders, otherPendingCount = 64))
    }
}
