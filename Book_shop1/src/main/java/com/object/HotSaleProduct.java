package com.object;

public class HotSaleProduct {
    private String productType;      // 商品类型：books, electronics等
    private int productId;           // 商品ID
    private String productName;      // 商品名称
    private int totalSold;           // 总销量
    private double price;            // 单价
    private String image;            // 商品图片
    private String merchantIds;      // 卖家ID列表
    private String extraInfo1;       // 额外信息1（作者/品牌/净重等）
    private String extraInfo2;       // 额外信息2（出版社/型号/保质期等）
    
    // 构造方法
    public HotSaleProduct() {}
    
    // Getters and Setters
    public String getProductType() {
        return productType;
    }
    
    public void setProductType(String productType) {
        this.productType = productType;
    }
    
    public int getProductId() {
        return productId;
    }
    
    public void setProductId(int productId) {
        this.productId = productId;
    }
    
    public String getProductName() {
        return productName;
    }
    
    public void setProductName(String productName) {
        this.productName = productName;
    }
    
    public int getTotalSold() {
        return totalSold;
    }
    
    public void setTotalSold(int totalSold) {
        this.totalSold = totalSold;
    }
    
    public double getPrice() {
        return price;
    }
    
    public void setPrice(double price) {
        this.price = price;
    }
    
    public String getImage() {
        return image;
    }
    
    public void setImage(String image) {
        this.image = image;
    }
    
    public String getMerchantIds() {
        return merchantIds;
    }
    
    public void setMerchantIds(String merchantIds) {
        this.merchantIds = merchantIds;
    }
    
    public String getExtraInfo1() {
        return extraInfo1;
    }
    
    public void setExtraInfo1(String extraInfo1) {
        this.extraInfo1 = extraInfo1;
    }
    
    public String getExtraInfo2() {
        return extraInfo2;
    }
    
    public void setExtraInfo2(String extraInfo2) {
        this.extraInfo2 = extraInfo2;
    }
}