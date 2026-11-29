package com.xingheyuzhuan.shiguangschedule.service

import androidx.compose.ui.graphics.toArgb
import com.xingheyuzhuan.shiguangschedule.data.db.widget.WidgetAppSettings
import com.xingheyuzhuan.shiguangschedule.data.db.widget.WidgetCourse
import com.xingheyuzhuan.shiguangschedule.data.model.ScheduleGridStyle
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNotEquals

class IosWidgetSnapshotTest {
    @Test
    fun snapshotKeepsTheCourseNameShortNameHolidayAndAllPaletteEntries() {
        val course = WidgetCourse(
            id = "course-2026-11-30", name = "高等数学（上）", teacher = "张老师", position = "A101",
            startTime = "08:00", endTime = "09:30", isSkipped = true, date = "2026-11-30", colorInt = 23,
            widgetShortName = "高数"
        )
        val settings = WidgetAppSettings(1, "2026-11-23", 18, 1)
        val style = ScheduleGridStyle()
        val snapshot = buildIosWidgetSnapshot(settings, listOf(course), style, "2027-01-03")
        val decoded = iosWidgetJson.decodeFromString<IosWidgetSnapshot>(iosWidgetJson.encodeToString(snapshot))
        val widgetCourse = decoded.courses.single()
        assertEquals(snapshot, decoded)
        assertEquals("高等数学（上）", widgetCourse.name)
        assertEquals("高等数学(上)", widgetCourse.formattedName)
        assertEquals("高数", widgetCourse.widgetShortName)
        assertEquals(true, widgetCourse.isSkipped)
        assertEquals(24, decoded.colors.size)
        decoded.colors.zip(style.courseColorMaps).forEach { (actual, expected) ->
            assertEquals(expected.light.toArgb().toUInt(), actual.lightArgb.toUInt(16))
            assertEquals(expected.dark.toArgb().toUInt(), actual.darkArgb.toUInt(16))
        }
    }

    @Test
    fun courseAndDateUpdatesProduceADifferentExport() {
        val style = ScheduleGridStyle()
        val course = WidgetCourse(
            id = "a", name = "数学", teacher = "", position = "", startTime = "08:00",
            endTime = "09:00", date = "2026-11-30", colorInt = 0
        )
        val before = buildIosWidgetSnapshot(null, listOf(course), style, "2026-12-20")
        assertNotEquals(before, buildIosWidgetSnapshot(null, listOf(course.copy(widgetShortName = "M")), style, "2026-12-20"))
        assertNotEquals(before, buildIosWidgetSnapshot(null, listOf(course), style, "2026-12-21"))
    }
}
