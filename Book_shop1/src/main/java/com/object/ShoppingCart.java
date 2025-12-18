package com.object;

import java.util.HashMap;

public class ShoppingCart {
    private HashMap<Product, Integer> cartItems; // 商品和数量
    
    public ShoppingCart() {
        cartItems = new HashMap<>();
    }
    
    // 添加商品到购物车
    public void addItem(Product product, int quantity) {
        if (cartItems.containsKey(product)) {
            int currentQty = cartItems.get(product);
            cartItems.put(product, currentQty + quantity);
        } else {
            cartItems.put(product, quantity);
        }
    }
    
    // 从购物车移除商品
    public void removeItem(Product product) {
        cartItems.remove(product);
    }
    
    // 更新商品数量
    public void updateQuantity(Product product, int quantity) {
        if (quantity <= 0) {
            cartItems.remove(product);
        } else {
            cartItems.put(product, quantity);
        }
    }
    
    // 获取购物车所有商品
    public HashMap<Product, Integer> getCartItems() {
        return cartItems;
    }
    
    // 获取购物车商品总数
    public int getTotalItems() {
        int total = 0;
        for (int qty : cartItems.values()) {
            total += qty;
        }
        return total;
    }
    
    // 计算总金额
    public double getTotalAmount() {
        double total = 0;
        for (HashMap.Entry<Product, Integer> entry : cartItems.entrySet()) {
            total += entry.getKey().getPrice() * entry.getValue();
        }
        return total;
    }
    
    // 清空购物车
    public void clearCart() {
        cartItems.clear();
    }
    
 // 在ShoppingCart类中添加
    public boolean isEmpty() {
        // 假设购物车的商品存储在cartItems集合中，根据实际属性调整
        return this.cartItems == null || this.cartItems.isEmpty();
    }
    
}