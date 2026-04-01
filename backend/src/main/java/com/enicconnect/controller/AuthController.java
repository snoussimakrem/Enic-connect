package com.enicconnect.controller;

import com.enicconnect.dto.*;
import com.enicconnect.model.*;
import com.enicconnect.service.*;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;
import javax.validation.Valid;

@RestController
@RequestMapping("/auth")
@RequiredArgsConstructor
public class AuthController {

    private final UserService userService;
    private final StudentService studentService;
    private final ProfessorService professorService;
    private final PasswordEncoder passwordEncoder;

    @PostMapping("/login")
    public ResponseEntity<ApiResponse<LoginResponse>> login(@Valid @RequestBody LoginRequest request) {
        try {
            User user = userService.getUserByEmail(request.getEmail())
                .orElseThrow(() -> new RuntimeException("Invalid email or password"));

            if (!passwordEncoder.matches(request.getPassword(), user.getPasswordHash())) {
                throw new RuntimeException("Invalid email or password");
            }

            if (!user.getIsActive()) {
                throw new RuntimeException("Account is deactivated. Please contact administrator.");
            }

            LoginResponse.LoginResponseBuilder responseBuilder = LoginResponse.builder()
                .userId(user.getId())
                .email(user.getEmail())
                .firstName(user.getFirstName())
                .lastName(user.getLastName())
                .role(user.getRole().name())
                .message("Login successful");

            if (user.getRole() == User.UserRole.STUDENT) {
                try {
                    Student student = studentService.getStudentByUserId(user.getId());
                    responseBuilder.studentId(student.getId())
                        .specialty(student.getSpecialty() != null ? student.getSpecialty().getCode().name() : null)
                        .riskScore(student.getRiskScore())
                        .riskLevel(student.getRiskLevel().name());
                } catch (Exception e) { }
            }

            if (user.getRole() == User.UserRole.PROFESSOR || user.getRole() == User.UserRole.CHAIR) {
                try {
                    Professor professor = professorService.getProfessorByUserId(user.getId());
                    responseBuilder.professorId(professor.getId())
                        .department(professor.getDepartment());
                } catch (Exception e) { }
            }

            return ResponseEntity.ok(ApiResponse.success(responseBuilder.build()));

        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                .body(ApiResponse.error(e.getMessage()));
        }
    }

    @PostMapping("/register")
    public ResponseEntity<ApiResponse<User>> register(@Valid @RequestBody RegisterRequest request) {
        try {
            User user = userService.createUser(
                request.getFirstName(), request.getLastName(),
                request.getEmail(), passwordEncoder.encode(request.getPassword()),
                request.getRole()
            );

            if (request.getRole() == User.UserRole.STUDENT && request.getSpecialtyId() != null) {
                studentService.createStudent(user.getId(), request.getSpecialtyId(),
                    request.getAcademicLevel(), request.getGroupName(),
                    request.getEnrollmentYear(), request.getCurrentSemester());
            }

            if ((request.getRole() == User.UserRole.PROFESSOR || request.getRole() == User.UserRole.CHAIR)
                && request.getDepartment() != null) {
                professorService.createProfessor(user.getId(), request.getDepartment(), request.getOfficeEmail());
            }

            return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("User registered successfully", user));

        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                .body(ApiResponse.error(e.getMessage()));
        }
    }
}
