<?php

namespace Tests\Feature;

use App\Models\FeedFormula;
use App\Models\FeedIngredient;
use App\Models\Pond;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class ApiSecurityTest extends TestCase
{
    use RefreshDatabase;

    private function pond(User $user): Pond
    {
        return Pond::create([
            'user_id' => $user->id, 'pond_name' => 'Kolam dummy', 'fish_type' => 'Nila',
            'fish_count' => 100, 'fish_age' => 30, 'average_weight' => 50,
            'target_harvest_day' => 90, 'estimated_price_per_kg' => 30000,
        ]);
    }

    public function test_all_collections_require_authentication(): void
    {
        foreach (['ponds', 'feed-ingredients', 'feed-formulas', 'feed-simulations', 'user'] as $path) {
            $this->getJson("/api/$path")->assertUnauthorized();
        }
    }

    public function test_pond_owner_can_edit_but_another_account_cannot(): void
    {
        $owner = User::factory()->create();
        $pond = $this->pond($owner);
        $this->actingAs($owner)->putJson("/api/ponds/{$pond->id}", ['pond_name' => 'Milik saya'])
            ->assertOk()->assertJsonPath('data.pond_name', 'Milik saya');
        $this->actingAs(User::factory()->create());
        $this->getJson("/api/ponds/{$pond->id}")->assertNotFound()->assertDontSee('Milik saya');
        $this->putJson("/api/ponds/{$pond->id}", ['pond_name' => 'Ditolak'])->assertNotFound();
        $this->deleteJson("/api/ponds/{$pond->id}")->assertNotFound();
        $this->assertDatabaseHas('ponds', ['id' => $pond->id, 'pond_name' => 'Milik saya']);
        $this->getJson('/api/ponds')->assertJsonCount(0, 'data');
    }

    public function test_private_ingredients_and_formulas_cannot_be_deleted_by_another_account(): void
    {
        $owner = User::factory()->create();
        $ingredient = FeedIngredient::create([
            'user_id' => $owner->id, 'name' => 'Dedak dummy', 'category' => 'Nabati', 'price_per_kg' => 5000,
        ]);
        $formula = FeedFormula::create([
            'user_id' => $owner->id, 'formula_name' => 'Racikan dummy',
            'ingredients' => [], 'total_cost_per_kg' => 5000,
        ]);
        $this->actingAs(User::factory()->create());
        $this->deleteJson("/api/feed-ingredients/{$ingredient->id}")->assertNotFound();
        $this->deleteJson("/api/feed-formulas/{$formula->id}")->assertNotFound();
        $this->assertModelExists($ingredient);
        $this->assertModelExists($formula);
    }

    public function test_simulation_must_reference_an_owned_pond(): void
    {
        $pond = $this->pond(User::factory()->create());
        $this->actingAs(User::factory()->create())->postJson('/api/feed-simulations', [
            'pond_id' => $pond->id, 'pond_name' => 'Kolam dummy', 'formula_id' => 0,
            'formula_name' => 'Campuran manual', 'daily_feed_kg' => 1,
            'factory_feed_price' => 15000, 'alternative_feed_price' => 10000,
            'daily_saving' => 5000, 'monthly_saving' => 150000,
        ])->assertUnprocessable()->assertJsonValidationErrors('pond_id');
        $this->assertDatabaseEmpty('feed_simulations');
    }

    public function test_api_ignores_forged_owner_on_creation(): void
    {
        $owner = User::factory()->create();
        $other = User::factory()->create();
        $this->actingAs($owner)->postJson('/api/ponds', [
            'user_id' => $other->id, 'pond_name' => 'Baru', 'fish_type' => 'Nila',
            'fish_count' => 100, 'fish_age' => 30, 'average_weight' => 50,
            'target_harvest_day' => 90, 'estimated_price_per_kg' => 30000,
        ])->assertCreated()->assertJsonPath('data.user_id', $owner->id);
    }

    public function test_login_attempts_are_limited(): void
    {
        for ($i = 0; $i < 10; $i++) {
            $this->postJson('/api/login', [
                'email' => 'missing@example.test', 'password' => 'wrong-password',
            ])->assertUnauthorized();
        }
        $this->postJson('/api/login', [
            'email' => 'missing@example.test', 'password' => 'wrong-password',
        ])->assertTooManyRequests();
    }

    public function test_issued_token_has_an_expiry_and_logout_revokes_it(): void
    {
        $user = User::factory()->create();
        $response = $this->postJson('/api/login', [
            'email' => $user->email, 'password' => 'password',
        ])->assertOk();
        $this->assertNotNull($user->tokens()->first()->expires_at);
        $token = $response->json('data.token');
        $this->withToken($token)->postJson('/api/logout')->assertOk();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/user')->assertUnauthorized();
    }

    public function test_cors_does_not_allow_arbitrary_origins(): void
    {
        $response = $this->withHeader('Origin', 'https://untrusted.example.test')->getJson('/api/user');
        $this->assertNotSame('*', $response->headers->get('Access-Control-Allow-Origin'));
        $this->assertNotSame('https://untrusted.example.test', $response->headers->get('Access-Control-Allow-Origin'));
    }
}
