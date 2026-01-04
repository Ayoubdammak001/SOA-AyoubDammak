package org.example.payments.controller;

import org.example.payments.model.Payment;
import org.example.payments.service.PaymentService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import jakarta.servlet.http.HttpServletRequest;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/payments")
public class PaymentController {

    private final PaymentService paymentService;

    public PaymentController(PaymentService paymentService) {
        this.paymentService = paymentService;
    }

    @GetMapping
    public ResponseEntity<List<Payment>> getAllPayments(HttpServletRequest request) {
        String traceId = request.getHeader("X-Request-ID");
        if (traceId == null) {
            traceId = request.getHeader("X-Correlation-ID");
        }
        System.out.println("TraceID: " + traceId + " - Getting all payments");
        return ResponseEntity.ok(paymentService.getAllPayments());
    }

    @GetMapping("/{id}")
    public ResponseEntity<Payment> getPaymentById(@PathVariable Long id, HttpServletRequest request) {
        String traceId = request.getHeader("X-Request-ID");
        if (traceId == null) {
            traceId = request.getHeader("X-Correlation-ID");
        }
        System.out.println("TraceID: " + traceId + " - Getting payment: " + id);
        return paymentService.getPaymentById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @PostMapping
    public ResponseEntity<Payment> processPayment(@RequestBody Payment payment, HttpServletRequest request) {
        String traceId = request.getHeader("X-Request-ID");
        if (traceId == null) {
            traceId = request.getHeader("X-Correlation-ID");
        }
        System.out.println("TraceID: " + traceId + " - Processing payment");
        
        // Simuler un traitement de paiement
        try {
            Thread.sleep(100); // Simuler un délai
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
        
        Payment processed = paymentService.processPayment(payment);
        return ResponseEntity.status(HttpStatus.CREATED).body(processed);
    }

    @GetMapping("/health")
    public ResponseEntity<Map<String, String>> health() {
        return ResponseEntity.ok(Map.of("status", "UP", "service", "payments-service"));
    }
}

