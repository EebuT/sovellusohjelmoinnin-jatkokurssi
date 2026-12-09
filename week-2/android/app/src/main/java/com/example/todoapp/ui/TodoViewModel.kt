package com.example.todoapp.ui

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.example.todoapp.model.Todo
import com.example.todoapp.network.RetrofitInstance
import kotlinx.coroutines.launch

class TodoViewModel : ViewModel() {

    // Part 3-5: a single todo
    var todo by mutableStateOf<Todo?>(null)
        private set

    // Part 6: the todo list
    var todos by mutableStateOf<List<Todo>>(emptyList())
        private set

    var isLoading by mutableStateOf(false)
        private set

    var errorMessage by mutableStateOf<String?>(null)
        private set

    // Own change: filter that hides completed todos
    var showOnlyOpen by mutableStateOf(false)
        private set

    val visibleTodos: List<Todo>
        get() = if (showOnlyOpen) todos.filter { !it.completed } else todos

    fun loadTodo() {
        viewModelScope.launch {
            isLoading = true
            errorMessage = null
            try {
                todo = RetrofitInstance.api.getTodo()
            } catch (e: Exception) {
                errorMessage = e.message ?: "Lataus epäonnistui"
            } finally {
                isLoading = false
            }
        }
    }

    fun loadTodos() {
        viewModelScope.launch {
            isLoading = true
            errorMessage = null
            try {
                // The API returns 200 items, keep the UI small
                todos = RetrofitInstance.api.getTodos().take(20)
            } catch (e: Exception) {
                errorMessage = e.message ?: "Lataus epäonnistui"
            } finally {
                isLoading = false
            }
        }
    }

    fun toggleShowOnlyOpen(value: Boolean) {
        showOnlyOpen = value
    }
}
