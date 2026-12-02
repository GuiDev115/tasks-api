<?php

namespace Tests\Feature;

use App\Models\Task;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class TaskTest extends TestCase
{
    use RefreshDatabase;

    public function test_can_list_tasks(): void
    {
        Task::factory()->count(3)->create();

        $this->getJson('/api/tasks')
            ->assertOk()
            ->assertJsonCount(3);
    }

    public function test_can_create_task(): void
    {
        $this->postJson('/api/tasks', ['title' => 'Nova tarefa'])
            ->assertCreated()
            ->assertJsonFragment(['title' => 'Nova tarefa']);
    }

    public function test_cannot_create_task_without_title(): void
    {
        $this->postJson('/api/tasks', [])
            ->assertUnprocessable();
    }

    public function test_can_show_task(): void
    {
        $task = Task::factory()->create();

        $this->getJson("/api/tasks/{$task->id}")
            ->assertOk()
            ->assertJsonFragment(['id' => $task->id]);
    }

    public function test_can_update_task(): void
    {
        $task = Task::factory()->create(['completed' => false]);

        $this->putJson("/api/tasks/{$task->id}", ['completed' => true])
            ->assertOk()
            ->assertJsonFragment(['completed' => true]);
    }

    public function test_can_delete_task(): void
    {
        $task = Task::factory()->create();

        $this->deleteJson("/api/tasks/{$task->id}")
            ->assertNoContent();

        $this->assertDatabaseMissing('tasks', ['id' => $task->id]);
    }
}
