package com.xingheyuzhuan.shiguangschedule.tool

import platform.Foundation.NSURL
import platform.UIKit.UIApplication

actual object PlatformUpdateStrategy {
    actual val isUpdateSupported: Boolean = false

    actual fun parseTargetUrl(response: ApiReleaseResponse): String? = null

    actual fun openUrl(url: String) {
        NSURL.URLWithString(url)?.let { UIApplication.sharedApplication.openURL(it) }
    }
}
