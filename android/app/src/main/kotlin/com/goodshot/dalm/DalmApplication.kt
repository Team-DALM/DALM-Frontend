package com.goodshot.dalm

import android.app.Application
import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build

/**
 * 푸시가 들어갈 알림 채널을 만든다.
 *
 * 화면(MainActivity)이 아니라 여기서 만들면, 앱을 업데이트한 뒤 한 번도 열지 않고
 * 푸시를 받아도 채널이 먼저 준비된다.
 */
class DalmApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
    }

    private fun createNotificationChannel() {
        // 알림 채널은 Android 8부터 있다.
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return

        val channel = NotificationChannel(
            getString(R.string.notification_channel_id),
            getString(R.string.notification_channel_name),
            // 엽서와 매칭은 급한 소식이 아니라, 소리는 내되 화면 위로 튀어나오지는 않게 한다.
            // 지금까지 쓰이던 Firebase 기본 채널과 같은 중요도라 더 시끄러워지지도 않는다.
            NotificationManager.IMPORTANCE_DEFAULT,
        )
        // 이미 있는 채널이면 이름만 기기 언어에 맞게 바뀐다.
        getSystemService(NotificationManager::class.java)
            ?.createNotificationChannel(channel)
    }
}
