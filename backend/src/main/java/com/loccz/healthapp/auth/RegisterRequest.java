package com.loccz.healthapp.auth;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

public record RegisterRequest(
        @NotBlank @Email @Size(max = 255) @Pattern(regexp = ".+@.+\\..+", message = "Email phải có tên miền, ví dụ ten@gmail.com") String email,
        @NotBlank @Size(min = 8, max = 72) String password) {
}
