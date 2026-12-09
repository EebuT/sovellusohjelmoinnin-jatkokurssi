package com.example.locationapp.data

import android.content.Context
import androidx.datastore.core.DataStore
import androidx.datastore.preferences.core.Preferences
import androidx.datastore.preferences.core.edit
import androidx.datastore.preferences.core.stringPreferencesKey
import androidx.datastore.preferences.preferencesDataStore
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map

// One DataStore file per app process
private val Context.dataStore: DataStore<Preferences> by preferencesDataStore(name = "settings")

// Small class that hides the DataStore details from the UI
class LastLocationStore(context: Context) {
    private val dataStore = context.applicationContext.dataStore

    private val lastLocationKey = stringPreferencesKey("last_location")

    // null when nothing has been saved yet
    val lastLocation: Flow<String?> = dataStore.data.map { prefs -> prefs[lastLocationKey] }

    suspend fun save(value: String) {
        dataStore.edit { prefs -> prefs[lastLocationKey] = value }
    }
}
