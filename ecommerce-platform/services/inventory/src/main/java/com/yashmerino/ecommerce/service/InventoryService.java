package com.yashmerino.ecommerce.service;

import com.yashmerino.ecommerce.dto.ReserveRequestDTO;
import com.yashmerino.ecommerce.dto.RestockRequestDTO;
import com.yashmerino.ecommerce.dto.StockResponseDTO;
import com.yashmerino.ecommerce.model.Inventory;
import com.yashmerino.ecommerce.repository.InventoryRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class InventoryService {

    private final InventoryRepository inventoryRepository;

    @Transactional(readOnly = true)
    public StockResponseDTO getStock(Long productId) {
        Inventory inventory = inventoryRepository.findByProductId(productId)
                .orElse(Inventory.builder()
                        .productId(productId)
                        .availableQuantity(0)
                        .reservedQuantity(0)
                        .status("OUT_OF_STOCK")
                        .build());

        return StockResponseDTO.builder()
                .productId(productId)
                .availableQuantity(inventory.getAvailableQuantity())
                .reservedQuantity(inventory.getReservedQuantity())
                .inStock(inventory.getAvailableQuantity() > 0)
                .build();
    }

    @Transactional
    public boolean reserveStock(ReserveRequestDTO request) {
        Inventory inventory = inventoryRepository.findByProductId(request.getProductId())
                .orElseThrow(() -> new RuntimeException("Product not found in inventory"));

        if (inventory.getAvailableQuantity() < request.getQuantity()) {
            return false;
        }

        inventory.setAvailableQuantity(inventory.getAvailableQuantity() - request.getQuantity());
        inventory.setReservedQuantity(inventory.getReservedQuantity() + request.getQuantity());
        if (inventory.getAvailableQuantity() == 0) {
            inventory.setStatus("OUT_OF_STOCK");
        }
        inventoryRepository.save(inventory);
        return true;
    }

    @Transactional
    public void releaseStock(ReserveRequestDTO request) {
        Inventory inventory = inventoryRepository.findByProductId(request.getProductId())
                .orElseThrow(() -> new RuntimeException("Product not found in inventory"));

        int qtyToRelease = Math.min(inventory.getReservedQuantity(), request.getQuantity());
        inventory.setReservedQuantity(inventory.getReservedQuantity() - qtyToRelease);
        inventory.setAvailableQuantity(inventory.getAvailableQuantity() + qtyToRelease);
        inventory.setStatus("IN_STOCK");
        inventoryRepository.save(inventory);
    }

    @Transactional
    public StockResponseDTO restock(RestockRequestDTO request) {
        Inventory inventory = inventoryRepository.findByProductId(request.getProductId())
                .orElse(Inventory.builder()
                        .productId(request.getProductId())
                        .availableQuantity(0)
                        .reservedQuantity(0)
                        .status("IN_STOCK")
                        .build());

        inventory.setAvailableQuantity(inventory.getAvailableQuantity() + request.getQuantity());
        inventory.setStatus("IN_STOCK");
        inventoryRepository.save(inventory);

        return getStock(request.getProductId());
    }
}
