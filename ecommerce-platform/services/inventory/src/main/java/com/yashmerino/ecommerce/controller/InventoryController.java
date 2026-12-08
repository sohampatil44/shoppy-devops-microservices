package com.yashmerino.ecommerce.controller;

import com.yashmerino.ecommerce.dto.ReserveRequestDTO;
import com.yashmerino.ecommerce.dto.RestockRequestDTO;
import com.yashmerino.ecommerce.dto.StockResponseDTO;
import com.yashmerino.ecommerce.service.InventoryService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/inventory")
@RequiredArgsConstructor
public class InventoryController {

    private final InventoryService inventoryService;

    @GetMapping("/{productId}")
    public ResponseEntity<StockResponseDTO> getStock(@PathVariable Long productId) {
        return ResponseEntity.ok(inventoryService.getStock(productId));
    }

    @PostMapping("/reserve")
    public ResponseEntity<String> reserveStock(@RequestBody ReserveRequestDTO request) {
        boolean reserved = inventoryService.reserveStock(request);
        if (reserved) {
            return ResponseEntity.ok("Stock reserved successfully");
        } else {
            return ResponseEntity.badRequest().body("Insufficient stock to reserve");
        }
    }

    @PostMapping("/release")
    public ResponseEntity<String> releaseStock(@RequestBody ReserveRequestDTO request) {
        inventoryService.releaseStock(request);
        return ResponseEntity.ok("Stock released successfully");
    }

    @PostMapping("/restock")
    public ResponseEntity<StockResponseDTO> restock(@RequestBody RestockRequestDTO request) {
        return ResponseEntity.ok(inventoryService.restock(request));
    }
}
