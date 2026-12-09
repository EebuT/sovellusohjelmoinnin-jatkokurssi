package com.example.todoapp.network

import com.example.todoapp.model.Todo
import retrofit2.http.GET

interface TodoApiService {
    // GET https://jsonplaceholder.typicode.com/todos/1 -> one object
    @GET("todos/1")
    suspend fun getTodo(): Todo

    // GET https://jsonplaceholder.typicode.com/todos -> JSON array
    @GET("todos")
    suspend fun getTodos(): List<Todo>
}
