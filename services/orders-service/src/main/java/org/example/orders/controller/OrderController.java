package org.example.orders.controller;

import org.example.orders.model.Order;
import org.example.orders.service.OrderService;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import jakarta.servlet.http.HttpServletRequest;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/orders")
public class OrderController {

    private final OrderService orderService;
    
    @Value("${service.version:v1}")
    private String serviceVersion;

    public OrderController(OrderService orderService) {
        this.orderService = orderService;
    }

    @GetMapping
    public ResponseEntity<List<Order>> getAllOrders(HttpServletRequest request) {
        String traceId = request.getHeader("X-Request-ID");
        if (traceId == null) {
            traceId = request.getHeader("X-Correlation-ID");
        }
        System.out.println("[" + serviceVersion + "] TraceID: " + traceId + " - Getting all orders");
        return ResponseEntity.ok(orderService.getAllOrders());
    }

    @GetMapping("/{id}")
    public ResponseEntity<Order> getOrderById(@PathVariable Long id, HttpServletRequest request) {
        String traceId = request.getHeader("X-Request-ID");
        if (traceId == null) {
            traceId = request.getHeader("X-Correlation-ID");
        }
        System.out.println("[" + serviceVersion + "] TraceID: " + traceId + " - Getting order: " + id);
        return orderService.getOrderById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @PostMapping
    public ResponseEntity<Order> createOrder(@RequestBody Order order, HttpServletRequest request) {
        String traceId = request.getHeader("X-Request-ID");
        if (traceId == null) {
            traceId = request.getHeader("X-Correlation-ID");
        }
        System.out.println("[" + serviceVersion + "] TraceID: " + traceId + " - Creating order");
        Order created = orderService.createOrder(order);
        return ResponseEntity.status(HttpStatus.CREATED).body(created);
    }

    @GetMapping("/version")
    public ResponseEntity<Map<String, String>> getVersion() {
        return ResponseEntity.ok(Map.of("version", serviceVersion, "service", "orders-service"));
    }

    @GetMapping("/health")
    public ResponseEntity<Map<String, String>> health() {
        return ResponseEntity.ok(Map.of("status", "UP", "service", "orders-service", "version", serviceVersion));
    }
}

