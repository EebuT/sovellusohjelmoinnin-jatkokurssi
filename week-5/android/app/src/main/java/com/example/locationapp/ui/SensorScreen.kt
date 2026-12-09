package com.example.locationapp.ui

import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.widget.Toast
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import androidx.core.net.toUri

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SensorScreen() {
    Scaffold(
        topBar = { TopAppBar(title = { Text("Laitetyökalut") }) }
    ) { innerPadding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
                .padding(16.dp)
                .verticalScroll(rememberScrollState()),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            // Week 5: location card with runtime permission and DataStore
            LocationCard()
            AccelerometerCard()
            // Own change (optional extra task): a second sensor
            LightSensorCard()
            WebPageButton()
        }
    }
}

@Composable
fun AccelerometerCard() {
    val context = LocalContext.current
    val sensorManager = remember {
        context.getSystemService(Context.SENSOR_SERVICE) as SensorManager
    }
    // null when the device has no accelerometer
    val sensor = remember { sensorManager.getDefaultSensor(Sensor.TYPE_ACCELEROMETER) }

    var x by remember { mutableFloatStateOf(0f) }
    var y by remember { mutableFloatStateOf(0f) }
    var z by remember { mutableFloatStateOf(0f) }

    // Register when the card enters the composition, unregister when it leaves
    DisposableEffect(sensor) {
        val listener = object : SensorEventListener {
            override fun onSensorChanged(event: SensorEvent) {
                x = event.values[0]
                y = event.values[1]
                z = event.values[2]
            }

            override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit
        }
        if (sensor != null) {
            sensorManager.registerListener(listener, sensor, SensorManager.SENSOR_DELAY_UI)
        }
        onDispose {
            sensorManager.unregisterListener(listener)
        }
    }

    SensorCard(title = "Kiihtyvyysanturi") {
        if (sensor == null) {
            Text("Laitteessa ei ole kiihtyvyysanturia.")
        } else {
            Text("x: %.2f  y: %.2f  z: %.2f m/s²".format(x, y, z))
            Text(tiltText(x), style = MaterialTheme.typography.titleMedium)
        }
    }
}

// Raw x value -> something the user understands
fun tiltText(x: Float): String = when {
    x > 2f -> "Kallistettu vasemmalle"
    x < -2f -> "Kallistettu oikealle"
    else -> "Suorassa"
}

@Composable
fun LightSensorCard() {
    val context = LocalContext.current
    val sensorManager = remember {
        context.getSystemService(Context.SENSOR_SERVICE) as SensorManager
    }
    val sensor = remember { sensorManager.getDefaultSensor(Sensor.TYPE_LIGHT) }
    var lux by remember { mutableStateOf<Float?>(null) }

    DisposableEffect(sensor) {
        val listener = object : SensorEventListener {
            override fun onSensorChanged(event: SensorEvent) {
                lux = event.values[0]
            }

            override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit
        }
        if (sensor != null) {
            sensorManager.registerListener(listener, sensor, SensorManager.SENSOR_DELAY_UI)
        }
        onDispose { sensorManager.unregisterListener(listener) }
    }

    SensorCard(title = "Valoisuusanturi") {
        when {
            sensor == null -> Text("Laitteessa ei ole valoisuusanturia.")
            lux == null -> Text("Odotetaan arvoa…")
            else -> {
                Text("%.0f lx".format(lux))
                Text(
                    when {
                        lux!! < 10f -> "Pimeä"
                        lux!! < 1000f -> "Normaali"
                        else -> "Kirkas"
                    },
                    style = MaterialTheme.typography.titleMedium
                )
            }
        }
    }
}

@Composable
fun WebPageButton() {
    val context = LocalContext.current
    Button(
        onClick = {
            // Implicit intent: Android picks an app that can open a web page
            val intent = Intent(Intent.ACTION_VIEW, "https://developer.android.com".toUri())
            try {
                context.startActivity(intent)
            } catch (e: ActivityNotFoundException) {
                Toast.makeText(
                    context,
                    "Laitteesta ei löytynyt selainta.",
                    Toast.LENGTH_LONG
                ).show()
            }
        },
        modifier = Modifier.fillMaxWidth()
    ) {
        Text("Avaa Android-dokumentaatio")
    }
}

@Composable
fun SensorCard(title: String, content: @Composable () -> Unit) {
    Card(modifier = Modifier.fillMaxWidth()) {
        Column(
            modifier = Modifier.padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(4.dp)
        ) {
            Text(title, style = MaterialTheme.typography.titleLarge)
            content()
        }
    }
}
