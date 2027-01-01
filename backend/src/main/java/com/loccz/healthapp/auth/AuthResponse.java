package com.loccz.healthapp.auth;

public record AuthResponse(String token, String email, Role role) {
}
