<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,com.data.ConnData" %>
<%@ page import="java.util.*" %>
<%
// 检查用户是否登录且是否为卖家
Integer userId = (Integer)session.getAttribute("user_id");
String userType = (String)session.getAttribute("user_type");
String shopName = (String)session.getAttribute("shop_name");

if (userId == null) {
    response.sendRedirect("login.jsp?error=请先登录");
    return;
}
if (!"seller".equals(userType)) {
    response.sendRedirect("buyer_home.jsp?error=只有卖家才能访问此页面");
    return;
}

// 获取订单状态筛选
String statusFilter = request.getParameter("status");
if (statusFilter == null || statusFilter.trim().isEmpty()) {
    statusFilter = "all";
}
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>卖家订单管理 - <%= shopName %></title>
<style>
    body { font-family: Arial, sans-serif; margin: 20px; background-color: #f5f5f5; }
    .container { max-width: 1400px; margin: 0 auto; background-color: white; padding: 20px; border-radius: 5px; box-shadow: 0 0 10px rgba(0,0,0,0.1); }
    .header { background-color: #4CAF50; color: white; padding: 20px; border-radius: 5px; margin-bottom: 20px; }
    .filter-tabs { margin: 20px 0; display: flex; flex-wrap: wrap; gap: 10px; }
    .filter-tabs a { 
        padding: 8px 16px; text-decoration: none; border-radius: 20px; 
        background-color: #f1f1f1; color: #333; transition: all 0.3s;
    }
    .filter-tabs a.active { background-color: #4CAF50; color: white; }
    .filter-tabs a:hover { background-color: #ddd; }
    table { width: 100%; border-collapse: collapse; margin-top: 20px; }
    th, td { padding: 12px; text-align: left; border-bottom: 1px solid #ddd; }
    th { background-color: #f2f2f2; font-weight: bold; }
    tr:hover { background-color: #f5f5f5; }
    .status { padding: 4px 12px; border-radius: 20px; font-size: 12px; font-weight: bold; }
    .status-pending { background-color: #fff3cd; color: #856404; }
    .status-paid { background-color: #d1ecf1; color: #0c5460; }
    .status-shipped { background-color: #d4edda; color: #155724; }
    .status-completed { background-color: #c3e6cb; color: #155724; }
    .status-cancelled { background-color: #f8d7da; color: #721c24; } /* 补充已取消样式 */
    .btn { padding: 6px 12px; border: none; border-radius: 4px; cursor: pointer; text-decoration: none; display: inline-block; font-size: 12px; }
    .btn-primary { background-color: #4CAF50; color: white; }
    .btn-secondary { background-color: #2196F3; color: white; }
    .btn-warning { background-color: #ff9800; color: white; }
    .search-box { margin-bottom: 20px; display: flex; gap: 10px; }
    .search-box input { flex: 1; padding: 10px; border: 1px solid #ddd; border-radius: 4px; }
    .search-box button { padding: 10px 20px; background-color: #4CAF50; color: white; border: none; border-radius: 4px; cursor: pointer; }
    .order-details { display: none; margin-top: 10px; padding: 15px; background-color: #f9f9f9; border-radius: 5px; }
    .order-details.active { display: block; }
    .detail-row { display: flex; margin-bottom: 10px; }
    .detail-label { width: 100px; color: #666; }
    .detail-value { flex: 1; }
    .empty-state { text-align: center; padding: 40px; color: #999; }
    .stats { display: flex; gap: 20px; margin-bottom: 20px; flex-wrap: wrap; }
    .stat-card { flex: 1; min-width: 200px; background-color: #f8f9fa; padding: 15px; border-radius: 5px; border-left: 4px solid #4CAF50; }
    .stat-value { font-size: 24px; font-weight: bold; color: #4CAF50; }
    .stat-label { color: #666; font-size: 14px; }
</style>
</head>
<body>
<div class="container">
    <!-- 头部信息 -->
    <div class="header">
        <h1>卖家订单管理</h1>
        <p>欢迎回来，<strong><%= session.getAttribute("username") %></strong> | 店铺：<strong><%= shopName %></strong></p>
        <div>
            <a href="seller_dashboard.jsp" class="btn btn-secondary">返回控制台</a>
            <a href="manage_products.jsp" class="btn btn-primary">商品管理</a>
        </div>
    </div>
    
    <!-- 统计信息 -->
    <div class="stats">
        <%
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            ConnData objData = new ConnData();
            conn = objData.getConn();
            
            // 今日订单统计（基于order_items的created_at）
            String todaySql = "SELECT COUNT(*) as count, IFNULL(SUM(subtotal),0) as amount FROM order_items " +
                             "WHERE merchant_id = ? AND DATE(created_at) = CURDATE()";
            pstmt = conn.prepareStatement(todaySql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();
        %>
        <div class="stat-card">
            <div class="stat-value">
                <% if (rs.next()) { %>
                    <%= rs.getInt("count") %>
                <% } else { %>
                    0
                <% } %>
            </div>
            <div class="stat-label">今日订单数</div>
        </div>
        <%
            rs.close();
            pstmt.close();
            
            // 待处理订单统计
            String pendingSql = "SELECT COUNT(*) as count FROM order_items " +
                               "WHERE merchant_id = ? AND item_status = '待处理'";
            pstmt = conn.prepareStatement(pendingSql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();
        %>
        <div class="stat-card">
            <div class="stat-value">
                <% if (rs.next()) { %>
                    <%= rs.getInt("count") %>
                <% } else { %>
                    0
                <% } %>
            </div>
            <div class="stat-label">待处理订单</div>
        </div>
        <%
            rs.close();
            pstmt.close();
            
            // 本月销售额
            String monthSql = "SELECT IFNULL(SUM(subtotal),0) as amount FROM order_items " +
                             "WHERE merchant_id = ? AND MONTH(created_at) = MONTH(CURDATE()) " +
                             "AND YEAR(created_at) = YEAR(CURDATE())";
            pstmt = conn.prepareStatement(monthSql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();
        %>
        <div class="stat-card">
            <div class="stat-value">
                <% if (rs.next()) { %>
                    ¥<%= String.format("%.2f", rs.getDouble("amount")) %>
                <% } else { %>
                    ¥0.00
                <% } %>
            </div>
            <div class="stat-label">本月销售额</div>
        </div>
        <%
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            try {
                if (rs != null) rs.close();
                if (pstmt != null) pstmt.close();
                if (conn != null) conn.close();
            } catch (Exception e) {}
        }
        %>
    </div>
    
    <!-- 搜索框 -->
    <div class="search-box">
        <input type="text" id="searchInput" placeholder="搜索订单号或商品名称...">
        <button onclick="searchOrders()">搜索</button>
    </div>
    
    <!-- 订单状态筛选 -->
    <div class="filter-tabs">
        <a href="seller_orders.jsp?status=all" class="<%= "all".equals(statusFilter) ? "active" : "" %>">全部订单</a>
        <a href="seller_orders.jsp?status=待处理" class="<%= "待处理".equals(statusFilter) ? "active" : "" %>">待处理</a>
        <a href="seller_orders.jsp?status=已发货" class="<%= "已发货".equals(statusFilter) ? "active" : "" %>">已发货</a>
        <a href="seller_orders.jsp?status=已完成" class="<%= "已完成".equals(statusFilter) ? "active" : "" %>">已完成</a>
    </div>
    
    <!-- 订单列表 -->
    <table>
        <thead>
            <tr>
                <th>订单号</th>
                <th>商品信息</th>
                <th>买家信息</th>
                <th>数量</th>
                <th>金额</th>
                <th>订单状态</th>
                <th>商品状态</th>
                <th>下单时间</th>
                <th>操作</th>
            </tr>
        </thead>
        <tbody>
        <%
        conn = null;
        pstmt = null;
        rs = null;
        PreparedStatement orderStmt = null;
        ResultSet orderRs = null;
        
        try {
            ConnData objData = new ConnData();
            conn = objData.getConn();
            
            // 构建查询SQL（核心修改：排序规则，已发货订单排最后）
            String sql = "SELECT oi.id, oi.merchant_id, oi.product_type, oi.product_id, oi.product_name, " +
                        "oi.price, oi.quantity, oi.subtotal, oi.item_status, oi.created_at as item_created_at, " +
                        "o.order_number, o.receiver_name, o.receiver_phone, o.created_at as order_created_at, " +
                        "o.status as order_status, u.username as buyer_name " +
                        "FROM order_items oi " +
                        "JOIN orders o ON oi.order_id = o.id " +
                        "JOIN users u ON o.buyer_id = u.id " +
                        "WHERE oi.merchant_id = ? ";
            
            if (!"all".equals(statusFilter)) {
                sql += " AND oi.item_status = ? ";
            }
            // 核心修改：排序规则 - 已发货的排最后，未发货的按时间降序
            sql += " ORDER BY " +
                   "CASE WHEN oi.item_status = '已发货' THEN 1 ELSE 0 END ASC, " + // 未发货=0在前，已发货=1在后
                   "oi.created_at DESC"; // 同状态下按创建时间降序
            
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            if (!"all".equals(statusFilter)) {
                pstmt.setString(2, statusFilter);
            }
            
            rs = pstmt.executeQuery();
            
            int orderCount = 0;
            while (rs.next()) {
                orderCount++;
                String itemStatus = rs.getString("item_status");
                String orderStatus = rs.getString("order_status");
                // 修复：获取下单时间（优先用订单明细的created_at）
                String createTime = rs.getString("item_created_at") != null ? rs.getString("item_created_at") : rs.getString("order_created_at");
                
                // 状态对应的CSS类
                String orderStatusClass = "";
                switch(orderStatus) {
                    case "待支付": orderStatusClass = "status-pending"; break;
                    case "已支付": orderStatusClass = "status-paid"; break;
                    case "已发货": orderStatusClass = "status-shipped"; break;
                    case "已完成": orderStatusClass = "status-completed"; break;
                    case "已取消": orderStatusClass = "status-cancelled"; break;
                    default: orderStatusClass = "status-pending"; break; // 兜底
                }
                
                String itemStatusClass = "";
                switch(itemStatus) {
                    case "待处理": itemStatusClass = "status-pending"; break;
                    case "已发货": itemStatusClass = "status-shipped"; break;
                    case "已完成": itemStatusClass = "status-completed"; break;
                    default: itemStatusClass = "status-pending"; break; // 兜底
                }

                // 查询该订单项对应的主订单状态（判断是否已支付）
                String mainOrderStatus = "待支付";
                try {
                    String orderStatusSql = "SELECT status FROM orders WHERE id = (SELECT order_id FROM order_items WHERE id = ?)";
                    orderStmt = conn.prepareStatement(orderStatusSql);
                    orderStmt.setInt(1, rs.getInt("id"));
                    orderRs = orderStmt.executeQuery();
                    if (orderRs.next()) {
                        mainOrderStatus = orderRs.getString("status");
                    }
                } catch (Exception e) {
                    e.printStackTrace();
                    mainOrderStatus = "待支付";
                }
        %>
            <!-- 核心修改：给订单行加class="order-row" -->
            <tr class="order-row">
                <td>
                    <strong><%= rs.getString("order_number") %></strong><br>
                    <small style="color: #666;">明细ID: <%= rs.getInt("id") %></small>
                </td>
                <td>
                    <strong><%= rs.getString("product_name") %></strong><br>
                    <small style="color: #666;">类型: <%= rs.getString("product_type") %></small>
                </td>
                <td>
                    <%= rs.getString("receiver_name") %><br>
                    <small style="color: #666;"><%= rs.getString("receiver_phone") %></small>
                </td>
                <td><%= rs.getInt("quantity") %></td>
                <td><strong style="color: #f60;">¥<%= String.format("%.2f", rs.getDouble("subtotal")) %></strong></td>
                <td><span class="status <%= orderStatusClass %>"><%= orderStatus %></span></td>
                <td><span class="status <%= itemStatusClass %>"><%= itemStatus %></span></td>
                <td><%= createTime %></td> <!-- 显示下单时间 -->
                <td>
                    <div style="display: flex; gap: 5px; flex-wrap: wrap;">
                        <%
                        // 核心修改：仅已支付、未取消、待处理的订单可发货
                        if ("已支付".equals(mainOrderStatus) && "待处理".equals(itemStatus) && !"已取消".equals(orderStatus)) {
                        %>
                        <a href="ship_order.jsp?item_id=<%= rs.getInt("id") %>" class="btn btn-primary" 
                           onclick="return confirm('确定要标记为发货吗？')">发货</a>
                        <%
                        } else if ("已发货".equals(itemStatus)) {
                        %>
                        <a href="complete_order.jsp?item_id=<%= rs.getInt("id") %>" class="btn btn-warning"
                           onclick="return confirm('确认订单已完成？')">完成</a>
                        <%
                        }
                        %>
                        <button class="btn btn-secondary" onclick="toggleDetails('details-<%= rs.getInt("id") %>')">详情</button>
                    </div>
                    
                    <!-- 详细信息（默认隐藏） -->
                    <div id="details-<%= rs.getInt("id") %>" class="order-details">
                        <div class="detail-row">
                            <div class="detail-label">商品ID:</div>
                            <div class="detail-value"><%= rs.getInt("product_id") %></div>
                        </div>
                        <div class="detail-row">
                            <div class="detail-label">买家:</div>
                            <div class="detail-value"><%= rs.getString("buyer_name") %></div>
                        </div>
                        <div class="detail-row">
                            <div class="detail-label">单价:</div>
                            <div class="detail-value">¥<%= String.format("%.2f", rs.getDouble("price")) %></div>
                        </div>
                        <div class="detail-row">
                            <div class="detail-label">小计:</div>
                            <div class="detail-value">¥<%= String.format("%.2f", rs.getDouble("subtotal")) %></div>
                        </div>
                        <div class="detail-row">
                            <div class="detail-label">下单时间:</div>
                            <div class="detail-value"><%= createTime %></div>
                        </div>
                    </div>
                </td>
            </tr>
        <%
                // 关闭当前循环的ResultSet和Statement
                if (orderRs != null) {
                    orderRs.close();
                    orderRs = null;
                }
                if (orderStmt != null) {
                    orderStmt.close();
                    orderStmt = null;
                }
            } // end while
            
            if (orderCount == 0) {
        %>
            <tr>
                <td colspan="9" class="empty-state">
                    <h3>暂无订单</h3>
                    <p>您的店铺还没有收到订单</p>
                </td>
            </tr>
        <%
            }
            
        } catch (Exception e) {
            e.printStackTrace();
        %>
            <tr>
                <td colspan="9" style="text-align: center; color: red; padding: 20px;">
                    加载订单数据时出错：<%= e.getMessage() %>
                </td>
            </tr>
        <%
        } finally {
            try {
                if (orderRs != null) orderRs.close();
                if (orderStmt != null) orderStmt.close();
                if (rs != null) rs.close();
                if (pstmt != null) pstmt.close();
                if (conn != null) conn.close();
            } catch (Exception e) {}
        }
        %>
        </tbody>
    </table>
    
    <div style="margin-top: 30px; text-align: center;">
        <a href="seller_dashboard.jsp" class="btn btn-primary">返回卖家中心</a>
    </div>
</div>

<script>
// 全局保存所有订单行
let orderRows = [];
// 页面加载初始化
window.onload = function() {
    // 获取所有订单行（排除暂无订单/错误行）
    orderRows = Array.from(document.querySelectorAll('.order-row'));
    // 绑定回车搜索
    document.getElementById('searchInput').addEventListener('keypress', function(e) {
        if (e.key === 'Enter') searchOrders();
    });
    console.log('卖家订单页面加载完成');
};

// 切换详细信息显示
function toggleDetails(id) {
    var details = document.getElementById(id);
    details.classList.toggle('active');
}

// 核心：纯前端搜索订单（极简版）
function searchOrders() {
    const keyword = document.getElementById('searchInput').value.trim().toLowerCase();
    if (!keyword) {
        // 无关键词：显示所有订单
        orderRows.forEach(row => row.style.display = '');
        alert('请输入搜索关键词');
        return;
    }
    
    // 过滤匹配的订单行
    let hasMatch = false;
    orderRows.forEach(row => {
        // 提取订单行所有文本（订单号、商品名、买家信息等）
        const rowText = row.innerText.toLowerCase();
        if (rowText.includes(keyword)) {
            row.style.display = ''; // 显示匹配行
            hasMatch = true;
        } else {
            row.style.display = 'none'; // 隐藏不匹配行
        }
    });
    
    // 无匹配结果提示
    const tbody = document.querySelector('table tbody');
    // 移除旧提示
    const oldTip = tbody.querySelector('.search-no-result');
    if (oldTip) oldTip.remove();
    
    if (!hasMatch) {
        // 添加新提示
        const tipRow = document.createElement('tr');
        tipRow.className = 'search-no-result';
        tipRow.innerHTML = `<td colspan="9" class="empty-state">
            <h3>未找到结果</h3>
            <p>没有找到包含“${keyword}”的订单</p>
        </td>`;
        tbody.appendChild(tipRow);
    }
}
</script>
</body>
</html>