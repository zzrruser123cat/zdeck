<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,com.data.ConnData" %>
<%@ page import="java.util.*" %>
<%
// 检查用户是否登录
Integer userId = (Integer)session.getAttribute("user_id");
String userType = (String)session.getAttribute("user_type");

if (userId == null) {
    response.sendRedirect("login.jsp?error=请先登录");
    return;
}

// 获取参数
String productType = request.getParameter("type");
String productId = request.getParameter("id");

if (productType == null || productId == null) {
    response.sendRedirect("seller_dashboard.jsp?error=参数错误");
    return;
}

// 验证ID是否为数字
if (!productId.matches("\\d+")) {
    response.sendRedirect("seller_dashboard.jsp?error=参数错误");
    return;
}

int id = Integer.parseInt(productId);

// 根据类型设置表名和标题
String tableName = "";
String pageTitle = "";
Map<String, String> columnNames = new HashMap<>();

switch(productType) {
    case "books": 
        tableName = "books";
        pageTitle = "图书详情";
        columnNames.put("name", "book_name");
        columnNames.put("author", "author");
        columnNames.put("publisher", "publisher");
        columnNames.put("isbn", "isbn");
        columnNames.put("code", "book_code");
        columnNames.put("category", "sub_category");
        break;
    case "electronics": 
        tableName = "electronics";
        pageTitle = "数码产品详情";
        columnNames.put("name", "product_name");
        columnNames.put("brand", "brand");
        columnNames.put("model", "model");
        columnNames.put("color", "color");
        columnNames.put("warranty", "warranty");
        columnNames.put("code", "product_code");
        columnNames.put("category", "sub_category");
        break;
    case "food_drinks": 
        tableName = "food_drinks";
        pageTitle = "食品饮料详情";
        columnNames.put("name", "product_name");
        columnNames.put("net_weight", "net_weight");
        columnNames.put("shelf_life", "shelf_life");
        columnNames.put("storage", "storage_method");
        columnNames.put("code", "product_code");
        columnNames.put("category", "sub_category");
        break;
    case "beauty_care": 
        tableName = "beauty_care";
        pageTitle = "美妆护肤详情";
        columnNames.put("name", "product_name");
        columnNames.put("type", "type");
        columnNames.put("volume", "volume");
        columnNames.put("shelf_life", "shelf_life");
        columnNames.put("code", "product_code");
        columnNames.put("category", "sub_category");
        break;
    case "sports_outdoor": 
        tableName = "sports_outdoor";
        pageTitle = "运动户外详情";
        columnNames.put("name", "product_name");
        columnNames.put("scene", "suitable_scene");
        columnNames.put("color", "color");
        columnNames.put("code", "product_code");
        columnNames.put("category", "sub_category");
        break;
    default: 
        response.sendRedirect("seller_dashboard.jsp?error=商品类型错误");
        return;
}

// 查询商品详情
Connection conn = null;
PreparedStatement pstmt = null;
ResultSet rs = null;
Map<String, Object> product = new HashMap<>();
String shopName = "";

try {
    ConnData objData = new ConnData();
    conn = objData.getConn();
    
    // 查询商品信息
    String sql = "SELECT p.*, u.shop_name FROM " + tableName + " p " +
                 "LEFT JOIN users u ON p.merchant_id = u.id " +
                 "WHERE p.id = ? AND p.merchant_id = ?";
    pstmt = conn.prepareStatement(sql);
    pstmt.setInt(1, id);
    pstmt.setInt(2, userId);
    rs = pstmt.executeQuery();
    
    if (rs.next()) {
        // 将结果集转换为Map
        ResultSetMetaData metaData = rs.getMetaData();
        int columnCount = metaData.getColumnCount();
        for (int i = 1; i <= columnCount; i++) {
            String columnName = metaData.getColumnName(i);
            Object value = rs.getObject(i);
            product.put(columnName, value);
        }
        shopName = rs.getString("shop_name");
    } else {
        response.sendRedirect("manage_products.jsp?type=" + productType + "&error=商品不存在或无权访问");
        return;
    }
} catch (Exception e) {
    e.printStackTrace();
    response.sendRedirect("manage_products.jsp?type=" + productType + "&error=加载商品详情失败");
    return;
} finally {
    try {
        if (rs != null) rs.close();
        if (pstmt != null) pstmt.close();
        if (conn != null) conn.close();
    } catch (Exception e) {}
}
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title><%= pageTitle %> - <%= product.get(columnNames.get("name")) %></title>
<style>
    * {
        margin: 0;
        padding: 0;
        box-sizing: border-box;
    }
    
    body {
        font-family: 'Microsoft YaHei', Arial, sans-serif;
        background-color: #f8f9fa;
        color: #333;
        line-height: 1.6;
    }
    
    .container {
        max-width: 1200px;
        margin: 0 auto;
        padding: 20px;
    }
    
    .header {
        background: linear-gradient(135deg, #8cc269 0%, #8cc269 100%);
        color: white;
        padding: 20px;
        border-radius: 10px;
        margin-bottom: 30px;
        box-shadow: 0 4px 15px rgba(0,0,0,0.1);
    }
    
    .header h1 {
        margin: 0;
        font-size: 28px;
        font-weight: 600;
    }
    
    .header p {
        margin: 10px 0 0;
        opacity: 0.9;
    }
    
    .product-container {
        display: flex;
        gap: 40px;
        background: white;
        border-radius: 15px;
        padding: 40px;
        box-shadow: 0 5px 25px rgba(0,0,0,0.08);
        margin-bottom: 30px;
    }
    
    .product-image {
        flex: 0 0 45%;
        position: relative;
    }
    
    .image-wrapper {
        position: relative;
        width: 100%;
        height: 400px;
        border-radius: 10px;
        overflow: hidden;
        box-shadow: 0 8px 25px rgba(0,0,0,0.1);
    }
    
    .product-img {
        width: 100%;
        height: 100%;
        object-fit: cover;
        transition: transform 0.5s ease;
    }
    
    .product-img:hover {
        transform: scale(1.05);
    }
    
    .image-badge {
        position: absolute;
        top: 15px;
        right: 15px;
        background: #ff4757;
        color: white;
        padding: 5px 15px;
        border-radius: 20px;
        font-size: 12px;
        font-weight: bold;
    }
    
    .product-info {
        flex: 1;
        padding: 20px 0;
    }
    
    .product-title {
        font-size: 28px;
        font-weight: 700;
        color: #2d3436;
        margin-bottom: 15px;
        line-height: 1.3;
    }
    
    .product-price {
        font-size: 32px;
        color: #ff6b6b;
        font-weight: 700;
        margin-bottom: 25px;
        padding-bottom: 20px;
        border-bottom: 2px dashed #eee;
    }
    
    .product-price span {
        font-size: 18px;
        color: #636e72;
        text-decoration: line-through;
        margin-left: 10px;
    }
    
    .info-grid {
        display: grid;
        grid-template-columns: repeat(2, 1fr);
        gap: 20px;
        margin-bottom: 25px;
    }
    
    .info-item {
        background: #f8f9fa;
        padding: 15px;
        border-radius: 8px;
        border-left: 4px solid #6c5ce7;
    }
    
    .info-label {
        display: block;
        font-size: 12px;
        color: #636e72;
        text-transform: uppercase;
        margin-bottom: 5px;
        font-weight: 600;
    }
    
    .info-value {
        font-size: 16px;
        color: #2d3436;
        font-weight: 500;
    }
    
    .stock-status {
        display: inline-flex;
        align-items: center;
        gap: 8px;
        padding: 8px 20px;
        border-radius: 20px;
        font-weight: 600;
        margin-bottom: 25px;
    }
    
    .in-stock {
        background: #d4edda;
        color: #155724;
    }
    
    .out-stock {
        background: #f8d7da;
        color: #721c24;
    }
    
    .status-dot {
        width: 10px;
        height: 10px;
        border-radius: 50%;
    }
    
    .in-stock .status-dot {
        background: #28a745;
    }
    
    .out-stock .status-dot {
        background: #dc3545;
    }
    
    .product-description {
        background: #f8f9fa;
        padding: 25px;
        border-radius: 10px;
        margin-top: 20px;
    }
    
    .description-title {
        font-size: 18px;
        font-weight: 600;
        color: #2d3436;
        margin-bottom: 15px;
        display: flex;
        align-items: center;
        gap: 10px;
    }
    
    .description-title i {
        color: #6c5ce7;
    }
    
    .description-content {
        color: #555;
        line-height: 1.8;
        white-space: pre-line;
    }
    
    .action-buttons {
        display: flex;
        gap: 15px;
        margin-top: 30px;
        padding-top: 25px;
        border-top: 2px solid #eee;
    }
    
    .btn {
        padding: 14px 28px;
        border: none;
        border-radius: 8px;
        font-size: 16px;
        font-weight: 600;
        cursor: pointer;
        text-decoration: none;
        display: inline-flex;
        align-items: center;
        justify-content: center;
        gap: 10px;
        transition: all 0.3s ease;
    }
    
    .btn-back {
        background: #7a859a;
        color: white;
    }
    
    .btn-edit {
        background: #fecc11;
        color: #212529;
    }
    
    .btn-delete {
        background: #f4574c;
        color: white;
    }
    
    .btn:hover {
        transform: translateY(-2px);
        box-shadow: 0 5px 15px rgba(0,0,0,0.1);
    }
    
    .btn-back:hover { background: #5a6268; }
    .btn-edit:hover { background: #e0a800; }
    .btn-delete:hover { background: #c82333; }
    
    .meta-info {
        background: white;
        border-radius: 15px;
        padding: 25px;
        margin-top: 30px;
        box-shadow: 0 5px 15px rgba(0,0,0,0.05);
    }
    
    .meta-grid {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
        gap: 20px;
    }
    
    .meta-item {
        text-align: center;
        padding: 15px;
        background: #f8f9fa;
        border-radius: 8px;
    }
    
    .meta-value {
        font-size: 24px;
        font-weight: 700;
        color: #6c5ce7;
        margin-bottom: 5px;
    }
    
    .meta-label {
        font-size: 14px;
        color: #636e72;
    }
    
    /* 响应式设计 */
    @media (max-width: 992px) {
        .product-container {
            flex-direction: column;
            gap: 30px;
        }
        
        .product-image {
            flex: none;
        }
        
        .image-wrapper {
            height: 350px;
        }
    }
    
    @media (max-width: 768px) {
        .info-grid {
            grid-template-columns: 1fr;
        }
        
        .action-buttons {
            flex-direction: column;
        }
        
        .btn {
            width: 100%;
        }
        
        .header h1 {
            font-size: 24px;
        }
        
        .product-title {
            font-size: 24px;
        }
        
        .product-price {
            font-size: 28px;
        }
    }
    
    @media (max-width: 480px) {
        .container {
            padding: 15px;
        }
        
        .product-container {
            padding: 25px;
        }
        
        .image-wrapper {
            height: 300px;
        }
        
        .header {
            padding: 15px;
        }
    }
</style>
</head>
<body>
<div class="container">
    <!-- 头部 -->
    <div class="header">
        <h1><%= pageTitle %></h1>
        <p>商品详情查看 - 店铺：<%= shopName %></p>
    </div>
    
    <!-- 商品详情区域 -->
    <div class="product-container">
        <!-- 左侧：商品图片 -->
        <div class="product-image">
            <div class="image-wrapper">
                <%
                String imageUrl = (String)product.get("image");
                if (imageUrl == null || imageUrl.isEmpty()) {
                    // 使用默认图片
                    imageUrl = "IMG/default_product.jpg";
                }
                %>
                <img src="<%= imageUrl %>" alt="<%= product.get(columnNames.get("name")) %>" class="product-img">
                <div class="image-badge">ID: <%= product.get("id") %></div>
            </div>
        </div>
        
        <!-- 右侧：商品信息 -->
        <div class="product-info">
            <h2 class="product-title"><%= product.get(columnNames.get("name")) %></h2>
            
            <div class="product-price">
                ¥<%= product.get("price") %>
                <% if (product.get("original_price") != null) { %>
                    <span>¥<%= product.get("original_price") %></span>
                <% } %>
            </div>
            
            <!-- 基本信息网格 -->
            <div class="info-grid">
                <div class="info-item">
                    <span class="info-label">商品编号</span>
                    <span class="info-value"><%= product.get(columnNames.get("code")) %></span>
                </div>
                
                <div class="info-item">
                    <span class="info-label">商品分类</span>
                    <span class="info-value"><%= product.get(columnNames.get("category")) %></span>
                </div>
                
                <% if (columnNames.containsKey("author")) { %>
                <div class="info-item">
                    <span class="info-label">作者</span>
                    <span class="info-value"><%= product.get(columnNames.get("author")) %></span>
                </div>
                <% } %>
                
                <% if (columnNames.containsKey("publisher")) { %>
                <div class="info-item">
                    <span class="info-label">出版社</span>
                    <span class="info-value"><%= product.get(columnNames.get("publisher")) %></span>
                </div>
                <% } %>
                
                <% if (columnNames.containsKey("isbn")) { %>
                <div class="info-item">
                    <span class="info-label">ISBN</span>
                    <span class="info-value"><%= product.get(columnNames.get("isbn")) %></span>
                </div>
                <% } %>
                
                <% if (columnNames.containsKey("brand")) { %>
                <div class="info-item">
                    <span class="info-label">品牌</span>
                    <span class="info-value"><%= product.get(columnNames.get("brand")) %></span>
                </div>
                <% } %>
                
                <% if (columnNames.containsKey("model")) { %>
                <div class="info-item">
                    <span class="info-label">型号</span>
                    <span class="info-value"><%= product.get(columnNames.get("model")) %></span>
                </div>
                <% } %>
                
                <% if (columnNames.containsKey("color")) { %>
                <div class="info-item">
                    <span class="info-label">颜色</span>
                    <span class="info-value"><%= product.get(columnNames.get("color")) %></span>
                </div>
                <% } %>
                
                <% if (columnNames.containsKey("warranty")) { %>
                <div class="info-item">
                    <span class="info-label">保修</span>
                    <span class="info-value"><%= product.get(columnNames.get("warranty")) %></span>
                </div>
                <% } %>
                
                <% if (columnNames.containsKey("net_weight")) { %>
                <div class="info-item">
                    <span class="info-label">净重</span>
                    <span class="info-value"><%= product.get(columnNames.get("net_weight")) %></span>
                </div>
                <% } %>
                
                <% if (columnNames.containsKey("shelf_life")) { %>
                <div class="info-item">
                    <span class="info-label">保质期</span>
                    <span class="info-value"><%= product.get(columnNames.get("shelf_life")) %></span>
                </div>
                <% } %>
                
                <% if (columnNames.containsKey("storage")) { %>
                <div class="info-item">
                    <span class="info-label">存储方法</span>
                    <span class="info-value"><%= product.get(columnNames.get("storage")) %></span>
                </div>
                <% } %>
                
                <% if (columnNames.containsKey("type")) { %>
                <div class="info-item">
                    <span class="info-label">类型</span>
                    <span class="info-value"><%= product.get(columnNames.get("type")) %></span>
                </div>
                <% } %>
                
                <% if (columnNames.containsKey("volume")) { %>
                <div class="info-item">
                    <span class="info-label">规格</span>
                    <span class="info-value"><%= product.get(columnNames.get("volume")) %></span>
                </div>
                <% } %>
                
                <% if (columnNames.containsKey("scene")) { %>
                <div class="info-item">
                    <span class="info-label">适用场景</span>
                    <span class="info-value"><%= product.get(columnNames.get("scene")) %></span>
                </div>
                <% } %>
            </div>
            
            <!-- 库存状态 -->
            <div class="stock-status <%= (Integer)product.get("stock") > 0 ? "in-stock" : "out-stock" %>">
                <div class="status-dot"></div>
                <%= (Integer)product.get("stock") > 0 ? "有货 (库存：" + product.get("stock") + "件)" : "缺货" %>
            </div>
            
            <!-- 操作按钮 -->
            <div class="action-buttons">
                <a href="manage_products.jsp?type=<%= productType %>" class="btn btn-back">
                    ← 返回列表
                </a>
                <a href="edit_product.jsp?type=<%= productType %>&id=<%= product.get("id") %>" class="btn btn-edit">
                    ✏️ 编辑商品
                </a>
                <a href="delete_product.jsp?type=<%= productType %>&id=<%= product.get("id") %>" 
                   class="btn btn-delete"
                   onclick="return confirm('确定要删除这个商品吗？此操作不可撤销！')">
                    🗑️ 删除商品
                </a>
            </div>
        </div>
    </div>
    
    <!-- 商品描述 -->
    <div class="product-description">
        <div class="description-title">
            <i>📝</i> 商品描述
        </div>
        <div class="description-content">
            <%= product.get("description") != null ? product.get("description") : "暂无详细描述" %>
        </div>
    </div>
    
    <!-- 元信息 -->
    <div class="meta-info">
        <div class="meta-grid">
            <div class="meta-item">
                <div class="meta-value">#<%= product.get("id") %></div>
                <div class="meta-label">商品ID</div>
            </div>
            <div class="meta-item">
                <div class="meta-value"><%= product.get("merchant_id") %></div>
                <div class="meta-label">商家ID</div>
            </div>
            <div class="meta-item">
                <div class="meta-value"><%= product.get("stock") %></div>
                <div class="meta-label">当前库存</div>
            </div>
            <div class="meta-item">
                <div class="meta-value"><%= shopName %></div>
                <div class="meta-label">所属店铺</div>
            </div>
        </div>
    </div>
</div>

<script>
// 页面交互脚本
document.addEventListener('DOMContentLoaded', function() {
    // 图片加载失败处理
    const productImg = document.querySelector('.product-img');
    if (productImg) {
        productImg.onerror = function() {
            this.src = 'IMG/default_product.jpg';
            this.alt = '图片加载失败';
        };
    }
    
    // 库存预警提示
    const stock = <%= product.get("stock") %>;
    if (stock > 0 && stock <= 10) {
        const stockElement = document.querySelector('.stock-status');
        if (stockElement) {
            const warning = document.createElement('div');
            warning.style.cssText = `
                margin-top: 10px;
                padding: 8px 15px;
                background: #fff3cd;
                color: #856404;
                border-radius: 5px;
                font-size: 14px;
                border-left: 4px solid #ffc107;
            `;
            warning.textContent = '⚠️ 库存较低，请及时补货';
            stockElement.parentNode.insertBefore(warning, stockElement.nextSibling);
        }
    }
    
    // 价格格式化
    const priceElement = document.querySelector('.product-price');
    if (priceElement) {
        const priceText = priceElement.textContent;
        const price = parseFloat(priceText.replace(/[^\d.]/g, ''));
        if (!isNaN(price)) {
            // 如果有折扣价，计算折扣
            const originalPriceElement = priceElement.querySelector('span');
            if (originalPriceElement) {
                const originalPrice = parseFloat(originalPriceElement.textContent.replace(/[^\d.]/g, ''));
                const discount = Math.round((1 - price / originalPrice) * 100);
                if (discount > 0) {
                    const discountBadge = document.createElement('span');
                    discountBadge.style.cssText = `
                        display: inline-block;
                        margin-left: 10px;
                        background: #ff4757;
                        color: white;
                        padding: 2px 8px;
                        border-radius: 3px;
                        font-size: 14px;
                        font-weight: bold;
                    `;
                    discountBadge.textContent = discount + '% OFF';
                    priceElement.appendChild(discountBadge);
                }
            }
        }
    }
    
    // 添加页面访问记录
    console.log('查看商品详情：', {
        productId: <%= product.get("id") %>,
        productType: '<%= productType %>',
        productName: '<%= product.get(columnNames.get("name")) %>'
    });
});
</script>
</body>
</html>