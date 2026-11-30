package com.civicworks.dto;

import com.civicworks.model.mysql.User;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class RegisterRequest {
    @NotBlank(message = "El email es obligatorio")
    @Email(message = "Formato de email inválido")
    private String email;

    @NotBlank(message = "La contraseña es obligatoria")
    @Size(min = 6, message = "La contraseña debe tener al menos 6 caracteres")
    private String password;

    @NotBlank(message = "El nombre completo es obligatorio")
    private String fullName;

    @NotBlank(message = "El país es obligatorio")
    private String country;

    @NotBlank(message = "La provincia es obligatoria")
    private String province;

    @NotBlank(message = "La localidad es obligatoria")
    private String locality;

    @NotBlank(message = "El domicilio es obligatorio")
    private String address;

    @NotNull(message = "El rol es obligatorio")
    private User.UserRole role;

    private String dni;
    private String cuit;

    public User toEntity() {
        return User.builder()
                .email(this.email)
                .password(this.password)
                .fullName(this.fullName)
                .country(this.country)
                .province(this.province)
                .locality(this.locality)
                .address(this.address)
                .role(this.role)
                .dni(this.dni)
                .cuit(this.cuit)
                .build();
    }
}
