<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,com.data.ConnData,java.util.*,com.object.*" %>
<%
// 获取热卖商品数据
List<HotSaleProduct> hotSaleList = new ArrayList<>();
ConnData objData = new ConnData();
objData.getConn();
PreparedStatement pstmt = null;
ResultSet rs = null;

try {
    // 查询下单次数最多的前5个商品
    String sql = "SELECT " +
                 "    oi.product_type, " +
                 "    oi.product_id, " +
                 "    oi.product_name, " +
                 "    SUM(oi.quantity) as total_sold, " +
                 "    oi.price, " +
                 "    GROUP_CONCAT(DISTINCT oi.merchant_id) as merchant_ids " +
                 "FROM order_items oi " +
                 "JOIN orders o ON oi.order_id = o.id " +
                 "WHERE o.status NOT IN ('已取消', '待支付') " +  // 排除已取消和待支付的订单
                 "GROUP BY oi.product_type, oi.product_id, oi.product_name, oi.price " +
                 "ORDER BY total_sold DESC " +
                 "LIMIT 5";
    
    pstmt = objData.getPsmt(sql);
    rs = pstmt.executeQuery();
    
    while (rs.next()) {
        HotSaleProduct product = new HotSaleProduct();
        product.setProductType(rs.getString("product_type"));
        product.setProductId(rs.getInt("product_id"));
        product.setProductName(rs.getString("product_name"));
        product.setTotalSold(rs.getInt("total_sold"));
        product.setPrice(rs.getDouble("price"));
        product.setMerchantIds(rs.getString("merchant_ids"));
        
        // 根据商品类型获取详细信息
        String detailSql = "";
        switch(product.getProductType()) {
            case "books":
                detailSql = "SELECT image, author, publisher FROM books WHERE id = ?";
                break;
            case "electronics":
                detailSql = "SELECT image, brand, model FROM electronics WHERE id = ?";
                break;
            case "food_drinks":
                detailSql = "SELECT image, net_weight, shelf_life FROM food_drinks WHERE id = ?";
                break;
            case "beauty_care":
                detailSql = "SELECT image, type, volume FROM beauty_care WHERE id = ?";
                break;
            case "sports_outdoor":
                detailSql = "SELECT image, suitable_scene, color FROM sports_outdoor WHERE id = ?";
                break;
        }
        
        if (!detailSql.isEmpty()) {
            PreparedStatement detailPstmt = objData.getPsmt(detailSql);
            detailPstmt.setInt(1, product.getProductId());
            ResultSet detailRs = detailPstmt.executeQuery();
            
            if (detailRs.next()) {
                String image = detailRs.getString("image");
                if (image == null || image.trim().isEmpty()) {
                    image = "IMG/default_product.jpg";
                }
                product.setImage(image);
                
                // 根据不同类型设置不同的额外信息
                switch(product.getProductType()) {
                    case "books":
                        product.setExtraInfo1(detailRs.getString("author"));
                        product.setExtraInfo2(detailRs.getString("publisher"));
                        break;
                    case "electronics":
                        product.setExtraInfo1(detailRs.getString("brand"));
                        product.setExtraInfo2(detailRs.getString("model"));
                        break;
                    case "food_drinks":
                        product.setExtraInfo1(detailRs.getString("net_weight"));
                        product.setExtraInfo2(detailRs.getString("shelf_life"));
                        break;
                    case "beauty_care":
                        product.setExtraInfo1(detailRs.getString("type"));
                        product.setExtraInfo2(detailRs.getString("volume"));
                        break;
                    case "sports_outdoor":
                        product.setExtraInfo1(detailRs.getString("suitable_scene"));
                        product.setExtraInfo2(detailRs.getString("color"));
                        break;
                }
            }
            detailRs.close();
            detailPstmt.close();
        }
        
        hotSaleList.add(product);
    }
    
} catch (Exception e) {
    e.printStackTrace();
} finally {
    try {
        if (rs != null) rs.close();
        if (pstmt != null) pstmt.close();
        objData.close();
    } catch (Exception e) {}
}
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>热卖榜单</title>
<style>
    * {
        margin: 0;
        padding: 0;
        box-sizing: border-box;
        font-family: "Inter", "微软雅黑", sans-serif;
    }
    
    body {
        background: linear-gradient(135deg, #fffef9 0%, #fffef9 100%);
        min-height: 100vh;
        padding: 40px 20px;
    }
    
    .container {
        max-width: 1200px;
        margin: 0 auto;
    }
    
    .header {
        text-align: center;
        margin-bottom: 40px;
        color: black;
    }
    
    .header h1 {
        font-size: 36px;
        font-weight: 700;
        margin-bottom: 10px;
        text-shadow: 2px 2px 4px rgba(0,0,0,0.3);
    }
    
    .header p {
        font-size: 18px;
        opacity: 0.9;
    }
    
    .ranking-container {
        background: white;
        border-radius: 20px;
        padding: 30px;
        box-shadow: 0 20px 40px rgba(0,0,0,0.1);
    }
    
    .ranking-card {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
        gap: 25px;
    }
    
    .product-card {
        background: #fff;
        border-radius: 15px;
        padding: 20px;
        box-shadow: 0 10px 20px rgba(0,0,0,0.08);
        transition: all 0.3s ease;
        border: 2px solid transparent;
        display: flex;
        flex-direction: column;
        height: 100%;
    }
    
    .product-card:hover {
        transform: translateY(-5px);
        box-shadow: 0 15px 30px rgba(0,0,0,0.15);
        border-color: #667eea;
    }
    
    .rank-badge {
        width: 40px;
        height: 40px;
        border-radius: 50%;
        background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        color: white;
        display: flex;
        align-items: center;
        justify-content: center;
        font-weight: bold;
        font-size: 18px;
        margin-bottom: 15px;
    }
    
    .product-info {
        flex-grow: 1;
    }
    
    .product-img-container {
        width: 100%;
        height: 200px;
        overflow: hidden;
        border-radius: 10px;
        margin-bottom: 15px;
    }
    
    .product-img {
        width: 100%;
        height: 100%;
        object-fit: cover;
        transition: transform 0.3s ease;
    }
    
    .product-card:hover .product-img {
        transform: scale(1.05);
    }
    
    .product-name {
        font-size: 18px;
        font-weight: 600;
        color: #333;
        margin-bottom: 10px;
        line-height: 1.4;
    }
    
    .product-details {
        margin-bottom: 15px;
    }
    
    .detail-item {
        display: flex;
        justify-content: space-between;
        margin-bottom: 5px;
        font-size: 14px;
        color: #666;
    }
    
    .detail-label {
        font-weight: 500;
    }
    
    .detail-value {
        color: #333;
    }
    
    .sold-info {
        background: linear-gradient(135deg, #4CA1AF 0%, #C4E0E5 100%);
        color: white;
        padding: 8px 15px;
        border-radius: 25px;
        font-weight: 600;
        text-align: center;
        margin: 15px 0;
        font-size: 16px;
    }
    
    .product-actions {
        display: flex;
        gap: 10px;
        margin-top: auto;
    }
    
    .btn-detail, .btn-cart {
        flex: 1;
        padding: 10px;
        border-radius: 8px;
        text-decoration: none;
        text-align: center;
        font-weight: 500;
        transition: all 0.3s ease;
    }
    
    .btn-detail {
        background: #667eea;
        color: white;
        border: 2px solid #667eea;
    }
    
    .btn-detail:hover {
        background: #5a67d8;
        transform: translateY(-2px);
    }
    
    .btn-cart {
        background: white;
        color: #667eea;
        border: 2px solid #667eea;
    }
    
    .btn-cart:hover {
        background: #667eea;
        color: white;
        transform: translateY(-2px);
    }
    
    .empty-message {
        text-align: center;
        padding: 60px;
        color: #666;
        font-size: 18px;
        grid-column: 1 / -1;
    }
    
    .navigation-buttons {
        display: flex;
        justify-content: center;
        gap: 20px;
        margin-top: 40px;
    }
    
    .nav-btn {
        padding: 12px 30px;
        background: white;
        color: #667eea;
        text-decoration: none;
        border-radius: 10px;
        font-weight: 600;
        border: 2px solid #667eea;
        transition: all 0.3s ease;
    }
    
    .nav-btn:hover {
        background: #667eea;
        color: white;
        transform: translateY(-2px);
    }
    
    @media (max-width: 768px) {
        .ranking-card {
            grid-template-columns: 1fr;
        }
        
        .header h1 {
            font-size: 28px;
        }
        
        .product-actions {
            flex-direction: column;
        }
        
        .navigation-buttons {
            flex-direction: column;
            align-items: center;
        }
        
        .nav-btn {
            width: 100%;
            max-width: 300px;
        }
    }
    
    /* 排名颜色样式 */
    .rank-1 .rank-badge { background: linear-gradient(135deg, #FFD700 0%, #FFA500 100%); }
    .rank-2 .rank-badge { background: linear-gradient(135deg, #C0C0C0 0%, #A9A9A9 100%); }
    .rank-3 .rank-badge { background: linear-gradient(135deg, #CD7F32 0%, #B87333 100%); }
</style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>🔥 热卖榜单 TOP 5</h1>
            <p>根据下单次数排名的畅销商品</p>
        </div>
        
        <div class="ranking-container">
            <% if (hotSaleList.isEmpty()) { %>
                <div class="empty-message">
                    <p>暂无热卖数据，快去购物吧！</p>
                </div>
            <% } else { %>
                <div class="ranking-card">
                    <% 
                    int rank = 0;
                    for (HotSaleProduct product : hotSaleList) { 
                        rank++;
                    %>
                        <div class="product-card rank-<%= rank %>">
                            <div class="rank-badge"><%= rank %></div>
                            <div class="product-img-container">
                                <img src="<%= product.getImage() %>" alt="<%= product.getProductName() %>" class="product-img">
                            </div>
                            
                            <div class="product-info">
                                <h3 class="product-name"><%= product.getProductName() %></h3>
                                
                                <div class="product-details">
                                    <% if (product.getExtraInfo1() != null && !product.getExtraInfo1().isEmpty()) { %>
                                        <div class="detail-item">
                                            <span class="detail-label">
                                                <% 
                                                switch(product.getProductType()) {
                                                    case "books": out.print("作者"); break;
                                                    case "electronics": out.print("品牌"); break;
                                                    case "food_drinks": out.print("净重"); break;
                                                    case "beauty_care": out.print("类型"); break;
                                                    case "sports_outdoor": out.print("场景"); break;
                                                }
                                                %>
                                            </span>
                                            <span class="detail-value"><%= product.getExtraInfo1() %></span>
                                        </div>
                                    <% } %>
                                    
                                    <% if (product.getExtraInfo2() != null && !product.getExtraInfo2().isEmpty()) { %>
                                        <div class="detail-item">
                                            <span class="detail-label">
                                                <% 
                                                switch(product.getProductType()) {
                                                    case "books": out.print("出版社"); break;
                                                    case "electronics": out.print("型号"); break;
                                                    case "food_drinks": out.print("保质期"); break;
                                                    case "beauty_care": out.print("规格"); break;
                                                    case "sports_outdoor": out.print("颜色"); break;
                                                }
                                                %>
                                            </span>
                                            <span class="detail-value"><%= product.getExtraInfo2() %></span>
                                        </div>
                                    <% } %>
                                    
                                    <div class="detail-item">
                                        <span class="detail-label">单价</span>
                                        <span class="detail-value"><%= String.format("%.2f", product.getPrice()) %>元</span>
                                    </div>
                                </div>
                                
                                <div class="sold-info">
                                    已售出：<%= product.getTotalSold() %> 件
                                </div>
                            </div>
                            
                            <div class="product-actions">
                                <a href="product_detail.jsp?type=<%= product.getProductType() %>&id=<%= product.getProductId() %>" class="btn-detail">查看详情</a>
                                <form action="add_to_cart.jsp" method="post" style="flex: 1;">
                                    <input type="hidden" name="product_type" value="<%= product.getProductType() %>">
                                    <input type="hidden" name="product_id" value="<%= product.getProductId() %>">
                                    <input type="hidden" name="product_name" value="<%= product.getProductName() %>">
                                    <input type="hidden" name="product_price" value="<%= product.getPrice() %>">
                                    <input type="hidden" name="quantity" value="1">
                                    <button type="submit" class="btn-cart">加入购物车</button>
                                </form>
                            </div>
                        </div>
                    <% } %>
                </div>
            <% } %>
            
            <div class="navigation-buttons">
                <a href="browse_products.jsp" class="nav-btn">浏览所有商品</a>
                <a href="buyer_home.jsp" class="nav-btn">返回首页</a>
            </div>
        </div>
    </div>
</body>
</html>