package com.example.shaking_using_native_kotlin
import android.content.BroadcastReceiver
import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import kotlin.math.sqrt

class MainActivity : FlutterActivity(){
    private val SENSOR_CHANNEL = "com.example.shaking_using_native_kotlin/sensor"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, SENSOR_CHANNEL).setStreamHandler(SensorStreamHandler(this))
    }
}

class SensorStreamHandler(private val context: Context) : EventChannel.StreamHandler, SensorEventListener {
    private var eventSink: EventChannel.EventSink? = null
    private var sensorManager: SensorManager? = null
    private var accelerometer: Sensor? = null
    private var lastShakeTime: Long = 0

    override fun onListen(
        arguments: Any?,
        events: EventChannel.EventSink?
    ) {
        eventSink = events
        // to get the sensor or the service from the system
        sensorManager = context.getSystemService(Context.SENSOR_SERVICE) as SensorManager

        accelerometer = sensorManager?.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)

        if (accelerometer == null) {
            eventSink?.error(
                "SENSOR_NOT_AVAILABLE",
                "Accelerometer not available on this device",
                null
            )
            return
        }

        val registered = sensorManager?.registerListener(
            this,
            accelerometer,
            SensorManager.SENSOR_DELAY_NORMAL
        )

        if (registered == null) {
            eventSink?.error(
                "REGISTRATION_FAILED",
                "Failed to register accelerometer listener",
                null
            )
        }

    }

    override fun onCancel(arguments: Any?) {
        sensorManager?.unregisterListener(this)

        sensorManager = null
        accelerometer = null
        eventSink = null
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {
        TODO("Not yet implemented")
    }

    override fun onSensorChanged(event: SensorEvent?) {
        if (event == null || event.values.size < 3) return

        val x = event.values[0]
        val y = event.values[1]
        val z = event.values[2]

        val acceleration = sqrt(x * x + y * y + z * z) - SensorManager.GRAVITY_EARTH

        val now = System.currentTimeMillis()

        if (acceleration > 12 && now - lastShakeTime > 1200) {
            lastShakeTime = now

            val data = hashMapOf<String, Any>(
                "force" to acceleration,
                "timestamp" to now
            )

            eventSink?.success(data)
        }
    }
}