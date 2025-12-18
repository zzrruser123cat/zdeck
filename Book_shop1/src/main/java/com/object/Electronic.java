package com.object;

public class Electronic extends Product {
    private String brand;
    private String model;
    private String color;
    private String warranty;
    
    public Electronic() {
        super();
        this.setCategory("electronics");
    }
    
    // Getter和Setter
    public String getBrand() { return brand; }
    public void setBrand(String brand) { this.brand = brand; }
    
    public String getModel() { return model; }
    public void setModel(String model) { this.model = model; }
    
    public String getColor() { return color; }
    public void setColor(String color) { this.color = color; }
    
    public String getWarranty() { return warranty; }
    public void setWarranty(String warranty) { this.warranty = warranty; }
}