package com.xingheyuzhuan.shiguangschedule.tool

import okio.FileSystem
import okio.Path.Companion.toPath
import okio.SYSTEM
import okio.openZip
import kotlin.random.Random
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

class IosZipUtilsTest {
    @Test
    fun backupCanBeReadByTheSharedZipReader() {
        val name = "tables/课程表.json"
        val contents = "{\"course\":\"高等数学（上）\",\"widgetShortName\":\"高数\"}\n".repeat(120)
        val archive = ZipUtils.createZip(linkedMapOf(name to contents.encodeToByteArray(), "empty" to ByteArray(0)))
        assertEquals(8, archive[8].toInt()) // ZIP local file header compression method.
        assertTrue(archive.size < contents.encodeToByteArray().size)

        val files = FileSystem.SYSTEM
        val path = FileSystem.SYSTEM_TEMPORARY_DIRECTORY / "schedule-ios-backup-${Random.nextLong()}.zip"
        try {
            files.write(path) { write(archive) }
            val zip = files.openZip(path)
            assertEquals(contents, zip.read(name.toPath()) { readUtf8() })
            assertEquals("", zip.read("empty".toPath()) { readUtf8() })
        } finally {
            files.delete(path)
        }
    }
}
