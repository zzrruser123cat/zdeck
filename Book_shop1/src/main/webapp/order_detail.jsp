<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,com.data.ConnData" %>
<%@ page import="java.util.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.math.BigDecimal" %>
<%
// 检查用户是否登录
Integer userId = (Integer)session.getAttribute("user_id");
String userType = (String)session.getAttribute("user_type");
String username = (String)session.getAttribute("username");

if (userId == null) {
    response.sendRedirect("login.jsp?error=" + java.net.URLEncoder.encode("请先登录", "UTF-8"));
    return;
}

// 获取订单ID
String orderId = request.getParameter("order_id");
if (orderId == null || !orderId.matches("\\d+")) {
    response.sendRedirect("buyer_orders.jsp?error=订单参数错误");
    return;
}

int orderIdInt = Integer.parseInt(orderId);

Connection conn = null;
PreparedStatement pstmt = null;
ResultSet rs = null;

// 存储订单主信息
Map<String, Object> orderInfo = new HashMap<>();
// 存储订单明细
List<Map<String, Object>> orderItems = new ArrayList<>();

try {
    ConnData objData = new ConnData();
    conn = objData.getConn();
    
    // 修改SQL查询：使用DATE_FORMAT直接格式化时间
    String sql = "SELECT id, order_number, total_amount, receiver_name, receiver_phone, receiver_address, " +
                 "payment_method, order_note, status, " +
                 "DATE_FORMAT(created_at, '%Y-%m-%d %H:%i:%s') as created_at, " +
                 "DATE_FORMAT(updated_at, '%Y-%m-%d %H:%i:%s') as updated_at " +
                 "FROM orders WHERE id = ? AND buyer_id = ?";
    pstmt = conn.prepareStatement(sql);
    pstmt.setInt(1, orderIdInt);
    pstmt.setInt(2, userId);
    rs = pstmt.executeQuery();
    
    if (rs.next()) {
        // 保存订单主信息
        ResultSetMetaData metaData = rs.getMetaData();
        int columnCount = metaData.getColumnCount();
        for (int i = 1; i <= columnCount; i++) {
            String columnName = metaData.getColumnName(i);
            Object value = rs.getObject(i);
            
            // 特殊处理BigDecimal类型
            if (value instanceof BigDecimal) {
                if ("price".equalsIgnoreCase(columnName) || "total_amount".equalsIgnoreCase(columnName) || 
                    "amount".equalsIgnoreCase(columnName) || "subtotal".equalsIgnoreCase(columnName)) {
                    value = ((BigDecimal)value).doubleValue();
                }
            }
            
            orderInfo.put(columnName, value);
        }
        
        // 关闭第一个结果集
        rs.close();
        pstmt.close();
        
        // 查询订单明细
        sql = "SELECT oi.*, u.shop_name as merchant_name " +
              "FROM order_items oi " +
              "LEFT JOIN users u ON oi.merchant_id = u.id " +
              "WHERE oi.order_id = ? " +
              "ORDER BY oi.id";
        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, orderIdInt);
        rs = pstmt.executeQuery();
        
        while (rs.next()) {
            Map<String, Object> item = new HashMap<>();
            ResultSetMetaData itemMetaData = rs.getMetaData();
            int itemColumnCount = itemMetaData.getColumnCount();
            for (int i = 1; i <= itemColumnCount; i++) {
                String columnName = itemMetaData.getColumnName(i);
                Object value = rs.getObject(i);
                
                // 特殊处理BigDecimal类型
                if (value instanceof BigDecimal) {
                    if ("price".equalsIgnoreCase(columnName) || "subtotal".equalsIgnoreCase(columnName)) {
                        value = ((BigDecimal)value).doubleValue();
                    }
                }
                
                item.put(columnName, value);
            }
            
            // 查询商品图片
            String productType = (String)item.get("product_type");
            int productId = 0;
            Object productIdObj = item.get("product_id");
            if (productIdObj != null) {
                if (productIdObj instanceof Integer) {
                    productId = (Integer)productIdObj;
                } else if (productIdObj instanceof Long) {
                    productId = ((Long)productIdObj).intValue();
                } else if (productIdObj instanceof Number) {
                    productId = ((Number)productIdObj).intValue();
                }
            }
            
            String imagePath = getProductImage(conn, productType, productId);
            item.put("product_image", imagePath);
            
            orderItems.add(item);
        }
    } else {
        response.sendRedirect("buyer_orders.jsp?error=订单不存在或无权访问");
        return;
    }
} catch (Exception e) {
    e.printStackTrace();
    response.sendRedirect("buyer_orders.jsp?error=加载订单详情失败：" + e.getMessage());
    return;
} finally {
    try {
        if (rs != null) rs.close();
        if (pstmt != null) pstmt.close();
        if (conn != null) conn.close();
    } catch (Exception e) {}
}
%>

<%!
// 获取商品图片的方法
private String getProductImage(Connection conn, String productType, int productId) throws SQLException {
    String imagePath = "IMG/default_product.jpg";
    String sql = "";
    String tableName = "";
    
    if (productType == null || productId <= 0) {
        return imagePath;
    }
    
    switch(productType) {
        case "books": tableName = "books"; break;
        case "electronics": tableName = "electronics"; break;
        case "food_drinks": tableName = "food_drinks"; break;
        case "beauty_care": tableName = "beauty_care"; break;
        case "sports_outdoor": tableName = "sports_outdoor"; break;
        default: return imagePath;
    }
    
    sql = "SELECT image FROM " + tableName + " WHERE id = ?";
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    
    try {
        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, productId);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            String dbImage = rs.getString("image");
            if (dbImage != null && !dbImage.trim().isEmpty()) {
                imagePath = dbImage;
            }
        }
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        if (rs != null) try { rs.close(); } catch (Exception e) {}
        if (pstmt != null) try { pstmt.close(); } catch (Exception e) {}
    }
    
    return imagePath;
}
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>订单详情 - <%= orderInfo.get("order_number") %></title>
<style>
    /* 保持原有的CSS样式不变，和之前一样 */
    * {
        margin: 0;
        padding: 0;
        box-sizing: border-box;
    }
    
    body {
        font-family: 'Microsoft YaHei', Arial, sans-serif;
        background-color: #f5f7fa;
        color: #333;
        line-height: 1.6;
    }
    
    .container {
        max-width: 1200px;
        margin: 0 auto;
        padding: 20px;
    }
    
    /* 面包屑导航 */
    .breadcrumbs {
        background: white;
        padding: 15px 20px;
        border-radius: 8px;
        margin-bottom: 20px;
        box-shadow: 0 2px 8px rgba(0,0,0,0.05);
    }
    
    .breadcrumbs a {
        color: #666;
        text-decoration: none;
        transition: color 0.2s;
    }
    
    .breadcrumbs a:hover {
        color: #4CAF50;
    }
    
    .breadcrumbs span {
        margin: 0 8px;
        color: #ccc;
    }
    
    /* 订单状态横幅 */
    .order-status-banner {
        background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        color: white;
        padding: 25px 30px;
        border-radius: 10px;
        margin-bottom: 30px;
        display: flex;
        justify-content: space-between;
        align-items: center;
        box-shadow: 0 4px 15px rgba(0,0,0,0.1);
    }
    
    .status-left h2 {
        margin: 0 0 10px 0;
        font-size: 24px;
        font-weight: 600;
    }
    
    .status-left p {
        margin: 5px 0;
        opacity: 0.9;
        font-size: 14px;
    }
    
    .status-right {
        text-align: right;
    }
    
    .status-badge {
        display: inline-block;
        padding: 8px 20px;
        background: rgba(255,255,255,0.2);
        border-radius: 20px;
        font-size: 14px;
        font-weight: 600;
        margin-bottom: 10px;
    }
    
    .total-amount {
        font-size: 28px;
        font-weight: 700;
    }
    
    /* 订单信息卡片 */
    .info-cards {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
        gap: 20px;
        margin-bottom: 30px;
    }
    
    .info-card {
        background: white;
        padding: 25px;
        border-radius: 10px;
        box-shadow: 0 3px 10px rgba(0,0,0,0.05);
    }
    
    .card-title {
        font-size: 16px;
        color: #666;
        margin-bottom: 15px;
        padding-bottom: 10px;
        border-bottom: 1px solid #eee;
        font-weight: 500;
    }
    
    .info-row {
        display: flex;
        margin-bottom: 12px;
        font-size: 14px;
    }
    
    .info-label {
        width: 80px;
        color: #888;
        flex-shrink: 0;
    }
    
    .info-value {
        flex: 1;
        color: #333;
        font-weight: 500;
    }
    
    /* 订单商品表格 */
    .order-items-table {
        background: white;
        border-radius: 10px;
        overflow: hidden;
        box-shadow: 0 3px 10px rgba(0,0,0,0.05);
        margin-bottom: 30px;
    }
    
    .items-header {
        display: flex;
        background: #f8f9fa;
        padding: 20px;
        font-weight: 500;
        color: #666;
        border-bottom: 1px solid #eee;
    }
    
    .item-col {
        padding: 0 10px;
    }
    
    .col-product { flex: 3; }
    .col-price { flex: 1; }
    .col-quantity { flex: 1; }
    .col-subtotal { flex: 1; }
    .col-status { flex: 1; }
    
    .item-row {
        display: flex;
        padding: 20px;
        border-bottom: 1px solid #f0f0f0;
        align-items: center;
    }
    
    .item-row:last-child {
        border-bottom: none;
    }
    
    .product-info {
        display: flex;
        align-items: center;
    }
    
    .product-img {
        width: 70px;
        height: 70px;
        object-fit: cover;
        border-radius: 8px;
        margin-right: 15px;
        border: 1px solid #eee;
    }
    
    .product-details {
        flex: 1;
    }
    
    .product-name {
        font-weight: 500;
        margin-bottom: 5px;
        color: #333;
    }
    
    .product-attr {
        font-size: 12px;
        color: #888;
    }
    
    .merchant-name {
        font-size: 12px;
        color: #4CAF50;
        margin-top: 3px;
    }
    
    .price, .quantity, .subtotal {
        text-align: center;
        color: #333;
        font-weight: 500;
    }
    
    .item-status {
        text-align: center;
    }
    
    .status-tag {
        display: inline-block;
        padding: 4px 12px;
        border-radius: 12px;
        font-size: 12px;
        font-weight: 500;
    }
    
    .status-pending { background: #fff3cd; color: #856404; }
    .status-shipped { background: #d4edda; color: #155724; }
    .status-completed { background: #d1ecf1; color: #0c5460; }
    
    /* 订单总计 */
    .order-total {
        background: white;
        padding: 25px 30px;
        border-radius: 10px;
        margin-bottom: 30px;
        box-shadow: 0 3px 10px rgba(0,0,0,0.05);
    }
    
    .total-grid {
        display: grid;
        grid-template-columns: repeat(2, 1fr);
        gap: 20px;
    }
    
    .total-item {
        display: flex;
        justify-content: space-between;
        padding: 10px 0;
        border-bottom: 1px dashed #eee;
    }
    
    .total-item:last-child {
        border-bottom: none;
        font-size: 18px;
        font-weight: 700;
        color: #e53e3e;
    }
    
    /* 操作按钮 */
    .action-buttons {
        display: flex;
        gap: 15px;
        justify-content: center;
        margin-top: 30px;
    }
    
    .btn {
        padding: 12px 30px;
        border: none;
        border-radius: 8px;
        font-size: 16px;
        font-weight: 500;
        cursor: pointer;
        text-decoration: none;
        display: inline-flex;
        align-items: center;
        justify-content: center;
        gap: 8px;
        transition: all 0.3s ease;
        min-width: 120px;
    }
    
    .btn-back {
        background: #6c757d;
        color: white;
    }
    
    .btn-pay {
        background: #4CAF50;
        color: white;
    }
    
    .btn-cancel {
        background: #dc3545;
        color: white;
    }
    
    .btn:hover {
        transform: translateY(-2px);
        box-shadow: 0 5px 15px rgba(0,0,0,0.1);
    }
    
    .btn-back:hover { background: #5a6268; }
    .btn-pay:hover { background: #45a049; }
    .btn-cancel:hover { background: #c82333; }
    
    /* 时间线 */
    .timeline {
        background: white;
        padding: 25px;
        border-radius: 10px;
        box-shadow: 0 3px 10px rgba(0,0,0,0.05);
        margin-bottom: 30px;
    }
    
    .timeline-title {
        font-size: 16px;
        color: #666;
        margin-bottom: 20px;
        font-weight: 500;
    }
    
    .timeline-steps {
        display: flex;
        justify-content: space-between;
        position: relative;
    }
    
    .timeline-steps:before {
        content: '';
        position: absolute;
        top: 20px;
        left: 0;
        right: 0;
        height: 2px;
        background: #e0e0e0;
        z-index: 1;
    }
    
    .timeline-step {
        display: flex;
        flex-direction: column;
        align-items: center;
        position: relative;
        z-index: 2;
        flex: 1;
    }
    
    .step-icon {
        width: 40px;
        height: 40px;
        border-radius: 50%;
        background: white;
        border: 2px solid #e0e0e0;
        display: flex;
        align-items: center;
        justify-content: center;
        margin-bottom: 10px;
        font-size: 18px;
        color: #999;
    }
    
    .step-icon.active {
        background: #4CAF50;
        border-color: #4CAF50;
        color: white;
    }
    
    .step-label {
        font-size: 12px;
        color: #999;
        text-align: center;
        max-width: 80px;
    }
    
    .step-label.active {
        color: #4CAF50;
        font-weight: 500;
    }
    
    /* 发货信息 */
    .shipping-info {
        background: white;
        padding: 25px;
        border-radius: 10px;
        box-shadow: 0 3px 10px rgba(0,0,0,0.05);
        margin-bottom: 30px;
    }
    
    .shipping-title {
        font-size: 16px;
        color: #666;
        margin-bottom: 15px;
        font-weight: 500;
    }
    
    .shipping-grid {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
        gap: 15px;
    }
    
    /* 响应式设计 */
    @media (max-width: 768px) {
        .order-status-banner {
            flex-direction: column;
            text-align: center;
            gap: 15px;
        }
        
        .status-right {
            text-align: center;
        }
        
        .items-header {
            display: none;
        }
        
        .item-row {
            flex-direction: column;
            gap: 15px;
            padding: 15px;
        }
        
        .item-col {
            width: 100%;
            text-align: left;
        }
        
        .product-info {
            width: 100%;
        }
        
        .price, .quantity, .subtotal, .item-status {
            display: flex;
            justify-content: space-between;
            padding: 5px 0;
        }
        
        .price:before { content: '单价：'; }
        .quantity:before { content: '数量：'; }
        .subtotal:before { content: '小计：'; }
        .item-status:before { content: '状态：'; }
        
        .action-buttons {
            flex-direction: column;
        }
        
        .btn {
            width: 100%;
        }
        
        .timeline-steps {
            flex-direction: column;
            gap: 20px;
        }
        
        .timeline-steps:before {
            display: none;
        }
        
        .timeline-step {
            flex-direction: row;
            align-items: center;
            gap: 15px;
        }
        
        .step-icon {
            margin-bottom: 0;
        }
    }
</style>
</head>
<body>
<div class="container">
    <!-- 面包屑导航 -->
    <div class="breadcrumbs">
        <a href="buyer_home.jsp">首页</a>
        <span>›</span>
        <a href="my_orders.jsp">我的订单</a>
        <span>›</span>
        <span>订单详情</span>
    </div>
    
    <!-- 订单状态横幅 -->
    <div class="order-status-banner">
        <div class="status-left">
            <h2>订单号：<%= orderInfo.get("order_number") %></h2>
            <%
            // 直接从数据库获取格式化后的时间
            String createdAtStr = (String)orderInfo.get("created_at");
            if (createdAtStr == null) {
                createdAtStr = "";
            }
            %>
            <p>创建时间：<%= createdAtStr %></p>
            <p>下单用户：<%= username %></p>
        </div>
        <div class="status-right">
            <div class="status-badge">
                <%= orderInfo.get("status") %>
            </div>
            <div class="total-amount">
                <%
                Object totalAmountObj = orderInfo.get("total_amount");
                String totalAmount = "0.00";
                if (totalAmountObj != null) {
                    if (totalAmountObj instanceof Double) {
                        totalAmount = String.format("%.2f", (Double)totalAmountObj);
                    } else if (totalAmountObj instanceof BigDecimal) {
                        totalAmount = ((BigDecimal)totalAmountObj).setScale(2, java.math.RoundingMode.HALF_UP).toString();
                    } else if (totalAmountObj instanceof Number) {
                        totalAmount = String.format("%.2f", ((Number)totalAmountObj).doubleValue());
                    } else {
                        totalAmount = totalAmountObj.toString();
                    }
                }
                %>
                ¥<%= totalAmount %>
            </div>
        </div>
    </div>
    
    <!-- 时间线 -->
    <div class="timeline">
        <div class="timeline-title">订单进度</div>
        <div class="timeline-steps">
            <%
            String orderStatus = (String)orderInfo.get("status");
            String[] steps = {"待支付", "已支付", "已发货", "已完成"};
            String[] icons = {"⏰", "💰", "🚚", "✅"};
            
            for (int i = 0; i < steps.length; i++) {
                boolean isActive = getStepStatus(orderStatus, i);
            %>
            <div class="timeline-step">
                <div class="step-icon <%= isActive ? "active" : "" %>">
                    <%= icons[i] %>
                </div>
                <div class="step-label <%= isActive ? "active" : "" %>">
                    <%= steps[i] %>
                </div>
            </div>
            <% } %>
        </div>
    </div>
    
    <!-- 订单信息卡片 -->
    <div class="info-cards">
        <!-- 收货信息 -->
        <div class="info-card">
            <div class="card-title">收货信息</div>
            <div class="info-row">
                <span class="info-label">收货人：</span>
                <span class="info-value"><%= orderInfo.get("receiver_name") %></span>
            </div>
            <div class="info-row">
                <span class="info-label">联系电话：</span>
                <span class="info-value"><%= orderInfo.get("receiver_phone") %></span>
            </div>
            <div class="info-row">
                <span class="info-label">收货地址：</span>
                <span class="info-value"><%= orderInfo.get("receiver_address") %></span>
            </div>
        </div>
        
        <!-- 支付信息 -->
        <div class="info-card">
            <div class="card-title">支付信息</div>
            <div class="info-row">
                <span class="info-label">支付方式：</span>
                <span class="info-value"><%= orderInfo.get("payment_method") %></span>
            </div>
            <div class="info-row">
                <span class="info-label">订单状态：</span>
                <span class="info-value"><%= orderInfo.get("status") %></span>
            </div>
            <div class="info-row">
                <span class="info-label">下单时间：</span>
                <span class="info-value"><%= createdAtStr %></span>
            </div>
        </div>
        
        <!-- 订单备注 -->
        <div class="info-card">
            <div class="card-title">订单备注</div>
            <div class="info-row" style="flex-direction: column; align-items: flex-start;">
                <span class="info-value" style="margin-top: 10px;">
                    <%= orderInfo.get("order_note") != null ? orderInfo.get("order_note") : "暂无备注" %>
                </span>
            </div>
        </div>
    </div>
    
    <!-- 订单商品列表 -->
    <div class="order-items-table">
        <div class="items-header">
            <div class="item-col col-product">商品信息</div>
            <div class="item-col col-price">单价</div>
            <div class="item-col col-quantity">数量</div>
            <div class="item-col col-subtotal">小计</div>
            <div class="item-col col-status">发货状态</div>
        </div>
        
        <%
        double itemsTotal = 0;
        for (Map<String, Object> item : orderItems) {
            Object priceObj = item.get("price");
            Object quantityObj = item.get("quantity");
            Object subtotalObj = item.get("subtotal");
            
            double price = 0.0;
            int quantity = 0;
            double subtotal = 0.0;
            
            // 处理price
            if (priceObj != null) {
                if (priceObj instanceof Double) {
                    price = (Double)priceObj;
                } else if (priceObj instanceof BigDecimal) {
                    price = ((BigDecimal)priceObj).doubleValue();
                } else if (priceObj instanceof Number) {
                    price = ((Number)priceObj).doubleValue();
                }
            }
            
            // 处理quantity
            if (quantityObj != null) {
                if (quantityObj instanceof Integer) {
                    quantity = (Integer)quantityObj;
                } else if (quantityObj instanceof Long) {
                    quantity = ((Long)quantityObj).intValue();
                } else if (quantityObj instanceof Number) {
                    quantity = ((Number)quantityObj).intValue();
                }
            }
            
            // 处理subtotal
            if (subtotalObj != null) {
                if (subtotalObj instanceof Double) {
                    subtotal = (Double)subtotalObj;
                } else if (subtotalObj instanceof BigDecimal) {
                    subtotal = ((BigDecimal)subtotalObj).doubleValue();
                } else if (subtotalObj instanceof Number) {
                    subtotal = ((Number)subtotalObj).doubleValue();
                }
            } else {
                subtotal = price * quantity;
            }
            
            itemsTotal += subtotal;
            
            String itemStatus = (String)item.get("item_status");
            String statusClass = "";
            if (itemStatus != null) {
                switch(itemStatus) {
                    case "待处理": statusClass = "status-pending"; break;
                    case "已发货": statusClass = "status-shipped"; break;
                    case "已完成": statusClass = "status-completed"; break;
                    default: statusClass = "status-pending";
                }
            } else {
                itemStatus = "待处理";
                statusClass = "status-pending";
            }
        %>
        <div class="item-row">
            <div class="item-col col-product">
                <div class="product-info">
                    <img src="<%= item.get("product_image") %>" class="product-img" 
                         alt="<%= item.get("product_name") %>">
                    <div class="product-details">
                        <div class="product-name"><%= item.get("product_name") %></div>
                        <div class="product-attr">
                            <%= item.get("product_type") %> | ID: <%= item.get("product_id") %>
                        </div>
                        <div class="merchant-name">店铺：<%= item.get("merchant_name") %></div>
                    </div>
                </div>
            </div>
            <div class="item-col col-price">¥<%= String.format("%.2f", price) %></div>
            <div class="item-col col-quantity"><%= quantity %></div>
            <div class="item-col col-subtotal">¥<%= String.format("%.2f", subtotal) %></div>
            <div class="item-col col-status">
                <span class="status-tag <%= statusClass %>"><%= itemStatus %></span>
            </div>
        </div>
        <% } %>
    </div>
    
    <!-- 订单总计 -->
    <div class="order-total">
        <div class="total-grid">
            <div></div>
            <div>
                <div class="total-item">
                    <span>商品合计：</span>
                    <span>¥<%= String.format("%.2f", itemsTotal) %></span>
                </div>
                <div class="total-item">
                    <span>运费：</span>
                    <span>¥0.00</span>
                </div>
                <div class="total-item">
                    <span>优惠：</span>
                    <span>-¥0.00</span>
                </div>
                <div class="total-item">
                    <span>实付金额：</span>
                    <span>¥<%= totalAmount %></span>
                </div>
            </div>
        </div>
    </div>
    
    <!-- 操作按钮 -->
    <div class="action-buttons">
        <a href="my_orders.jsp" class="btn btn-back">
            ← 返回订单列表
        </a>
        
        <% if ("待支付".equals(orderStatus)) { %>
        <a href="pay_order.jsp?order_id=<%= orderInfo.get("id") %>" class="btn btn-pay">
            💰 立即支付
        </a>
        <a href="cancel_order.jsp?order_id=<%= orderInfo.get("id") %>" 
           class="btn btn-cancel"
           onclick="return confirm('确定要取消订单吗？')">
            ❌ 取消订单
        </a>
        <% } %>
        
        <% if ("已发货".equals(orderStatus)) { %>
        <a href="confirm_receipt.jsp?order_id=<%= orderInfo.get("id") %>" 
           class="btn btn-pay"
           onclick="return confirm('确认收到商品了吗？')">
            ✅ 确认收货
        </a>
        <% } %>
    </div>
</div>

<script>
// 页面加载完成后执行
document.addEventListener('DOMContentLoaded', function() {
    // 图片加载失败处理
    const productImages = document.querySelectorAll('.product-img');
    productImages.forEach(img => {
        img.onerror = function() {
            this.src = 'IMG/default_product.jpg';
            this.alt = '图片加载失败';
        };
    });
    
    // 更新页面标题
    document.title = '订单详情 - ' + '<%= orderInfo.get("order_number") %>';
});
</script>
</body>
</html>

<%!
// 辅助方法：判断时间线步骤状态
private boolean getStepStatus(String orderStatus, int stepIndex) {
    if (orderStatus == null) return false;
    
    String[] statusOrder = {"待支付", "已支付", "已发货", "已完成"};
    
    // 找到当前状态的索引
    int currentIndex = -1;
    for (int i = 0; i < statusOrder.length; i++) {
        if (statusOrder[i].equals(orderStatus)) {
            currentIndex = i;
            break;
        }
    }
    
    // 如果未找到状态，返回false
    if (currentIndex == -1) return false;
    
    // 已完成的步骤
    return stepIndex <= currentIndex;
}
%>