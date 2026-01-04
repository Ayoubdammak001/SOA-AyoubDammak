package org.example.orders.service;

import org.example.orders.model.Order;
import org.example.orders.model.OrderItem;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.*;
import java.util.concurrent.atomic.AtomicLong;

@Service
public class OrderService {
    private final Map<Long, Order> orders = new HashMap<>();
    private final AtomicLong idGenerator = new AtomicLong(1);

    public OrderService() {
        // Données de test
        Order order1 = new Order();
        order1.setId(1L);
        order1.setCustomerId("customer-001");
        order1.setStatus("PENDING");
        order1.setTotalAmount(150.50);
        order1.setCreatedAt(LocalDateTime.now());
        order1.setItems(Arrays.asList(
            new OrderItem("prod-001", "Laptop", 1, 150.50)
        ));
        orders.put(1L, order1);

        Order order2 = new Order();
        order2.setId(2L);
        order2.setCustomerId("customer-002");
        order2.setStatus("CONFIRMED");
        order2.setTotalAmount(75.25);
        order2.setCreatedAt(LocalDateTime.now().minusHours(2));
        order2.setItems(Arrays.asList(
            new OrderItem("prod-002", "Mouse", 2, 37.625)
        ));
        orders.put(2L, order2);
    }

    public List<Order> getAllOrders() {
        return new ArrayList<>(orders.values());
    }

    public Optional<Order> getOrderById(Long id) {
        return Optional.ofNullable(orders.get(id));
    }

    public Order createOrder(Order order) {
        order.setId(idGenerator.getAndIncrement());
        order.setCreatedAt(LocalDateTime.now());
        if (order.getStatus() == null) {
            order.setStatus("PENDING");
        }
        orders.put(order.getId(), order);
        return order;
    }
}

