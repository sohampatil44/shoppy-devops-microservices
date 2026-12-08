package com.yashmerino.ecommerce.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class StockResponseDTO {
    private Long productId;
    private Integer availableQuantity;
    private Integer reservedQuantity;
    private boolean inStock;
}
