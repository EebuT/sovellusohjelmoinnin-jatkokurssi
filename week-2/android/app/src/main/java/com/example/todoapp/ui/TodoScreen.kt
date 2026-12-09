package com.example.todoapp.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import com.example.todoapp.model.Todo

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun TodoScreen(viewModel: TodoViewModel = viewModel()) {
    Scaffold(
        topBar = { TopAppBar(title = { Text("Todo Viewer") }) }
    ) { innerPadding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
                .padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                OutlinedButton(onClick = { viewModel.loadTodo() }) {
                    Text("Lataa yksi")
                }
                Button(onClick = { viewModel.loadTodos() }) {
                    Text("Lataa lista")
                }
            }

            // Own change: show only unfinished todos + item count
            Row(verticalAlignment = Alignment.CenterVertically) {
                Switch(
                    checked = viewModel.showOnlyOpen,
                    onCheckedChange = { viewModel.toggleShowOnlyOpen(it) }
                )
                Spacer(Modifier.width(8.dp))
                Text("Näytä vain keskeneräiset")
            }

            when {
                viewModel.isLoading -> CircularProgressIndicator()
                viewModel.errorMessage != null -> Text(
                    text = "Virhe: ${viewModel.errorMessage}",
                    color = MaterialTheme.colorScheme.error
                )
            }

            viewModel.todo?.let { todo ->
                Text("Yksittäinen tehtävä (/todos/1)", style = MaterialTheme.typography.labelLarge)
                TodoCard(todo)
            }

            if (viewModel.todos.isNotEmpty()) {
                // Own change: count of shown items
                Text(
                    "Näytetään ${viewModel.visibleTodos.size} / ${viewModel.todos.size} tehtävää",
                    style = MaterialTheme.typography.labelLarge
                )
            }

            LazyColumn(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                items(viewModel.visibleTodos, key = { it.id }) { todo ->
                    TodoCard(todo)
                }
            }
        }
    }
}

@Composable
fun TodoCard(todo: Todo) {
    // Own change: completed todos get a green card
    val colors = if (todo.completed) {
        CardDefaults.cardColors(containerColor = Color(0xFFDFF5E1))
    } else {
        CardDefaults.cardColors()
    }
    Card(modifier = Modifier.fillMaxWidth(), colors = colors) {
        Column(Modifier.padding(12.dp)) {
            Text("#${todo.id}  ${todo.title}", style = MaterialTheme.typography.titleSmall)
            Text(
                if (todo.completed) "Valmis" else "Kesken",
                style = MaterialTheme.typography.bodySmall
            )
        }
    }
}
