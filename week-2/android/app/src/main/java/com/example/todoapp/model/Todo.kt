package com.example.todoapp.model

import kotlinx.serialization.Serializable

// Matches one object from https://jsonplaceholder.typicode.com/todos
@Serializable
data class Todo(
    val userId: Int,
    val id: Int,
    val title: String,
    val completed: Boolean
)
