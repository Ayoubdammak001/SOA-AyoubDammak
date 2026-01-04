package org.example.payments.service;

import org.example.payments.model.Payment;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.*;
import java.util.concurrent.atomic.AtomicLong;

@Service
public class PaymentService {
    private final Map<Long, Payment> payments = new HashMap<>();
    private final AtomicLong idGenerator = new AtomicLong(1);

    public PaymentService() {
        // Données de test
        Payment payment1 = new Payment();
        payment1.setId(1L);
        payment1.setOrderId("order-001");
        payment1.setCustomerId("customer-001");
        payment1.setAmount(150.50);
        payment1.setCurrency("EUR");
        payment1.setPaymentMethod("CREDIT_CARD");
        payment1.setStatus("COMPLETED");
        payment1.setTransactionId("TXN-001");
        payment1.setProcessedAt(LocalDateTime.now().minusHours(1));
        payments.put(1L, payment1);

        Payment payment2 = new Payment();
        payment2.setId(2L);
        payment2.setOrderId("order-002");
        payment2.setCustomerId("customer-002");
        payment2.setAmount(75.25);
        payment2.setCurrency("EUR");
        payment2.setPaymentMethod("PAYPAL");
        payment2.setStatus("COMPLETED");
        payment2.setTransactionId("TXN-002");
        payment2.setProcessedAt(LocalDateTime.now().minusMinutes(30));
        payments.put(2L, payment2);
    }

    public List<Payment> getAllPayments() {
        return new ArrayList<>(payments.values());
    }

    public Optional<Payment> getPaymentById(Long id) {
        return Optional.ofNullable(payments.get(id));
    }

    public Payment processPayment(Payment payment) {
        payment.setId(idGenerator.getAndIncrement());
        payment.setProcessedAt(LocalDateTime.now());
        payment.setStatus("COMPLETED");
        payment.setTransactionId("TXN-" + String.format("%06d", payment.getId()));
        payments.put(payment.getId(), payment);
        return payment;
    }
}

