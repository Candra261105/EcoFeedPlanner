<?php

namespace Tests\Feature;

use Tests\TestCase;

class HealthTest extends TestCase
{
    public function test_root_returns_status_json(): void
    {
        $this->getJson('/')
            ->assertOk()
            ->assertJson(['status' => 'ok']);
    }
}
