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

// 获取要管理的商品类型
String productType = request.getParameter("type");
if (productType == null) {
    productType = "books"; // 默认显示图书
}

String pageTitle = "";
String tableName = "";
switch(productType) {
    case "books": 
        pageTitle = "图书管理";
        tableName = "books";
        break;
    case "electronics": 
        pageTitle = "数码产品管理";
        tableName = "electronics";
        break;
    case "food_drinks": 
        pageTitle = "食品饮料管理";
        tableName = "food_drinks";
        break;
    case "beauty_care": 
        pageTitle = "美妆护肤管理";
        tableName = "beauty_care";
        break;
    case "sports_outdoor": 
        pageTitle = "运动户外管理";
        tableName = "sports_outdoor";
        break;
    default: 
        pageTitle = "商品管理";
        tableName = "books";
}
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title><%= pageTitle %> - <%= shopName %></title>
<style>
    body { 
        font-family: 'Microsoft YaHei', Arial, sans-serif; 
        margin: 0; 
        padding: 20px; 
        background-color: #f5f5f5;
    }
    .container { 
        max-width: 1200px; 
        margin: 0 auto; 
        background-color: white; 
        border-radius: 5px; 
        box-shadow: 0 0 10px rgba(0,0,0,0.1);
        padding: 20px;
    }
    .header { 
        background-color: #bacf65; 
        color: white; 
        padding: 20px; 
        border-radius: 5px 5px 0 0;
        margin-bottom: 20px;
    }
    .nav-tabs { 
        background-color: #f8f9fa; 
        padding: 10px; 
        border-radius: 5px;
        margin-bottom: 20px;
    }
    .nav-tabs a { 
        padding: 10px 20px; 
        margin-right: 5px; 
        text-decoration: none; 
        color: #333;
        background-color: #e9ecef;
        border-radius: 5px;
        display: inline-block;
    }
    .nav-tabs a.active { 
        background-color: #4CAF50; 
        color: white; 
    }
    .nav-tabs a:hover { 
        background-color: #ddd; 
    }
    .btn { 
        padding: 8px 16px; 
        border: none; 
        border-radius: 4px; 
        cursor: pointer; 
        text-decoration: none;
        display: inline-block;
        font-size: 14px;
    }
    .btn-primary { 
        background-color: #4CAF50; 
        color: white; 
    }
    .btn-primary:hover { 
        background-color: #45a049; 
    }
    .btn-warning { 
        background-color: #ff9800; 
        color: white; 
    }
    .btn-warning:hover { 
        background-color: #e68900; 
    }
    .btn-danger { 
        background-color: #f44336; 
        color: white; 
    }
    .btn-danger:hover { 
        background-color: #d32f2f; 
    }
    .btn-success { 
        background-color: #6cbcff; 
        color: white; 
    }
    .btn-success:hover { 
        background-color: #1976D2; 
    }
    .action-buttons { 
        margin-bottom: 20px; 
        display: flex;
        justify-content: space-between;
        align-items: center;
    }
    table { 
        width: 100%; 
        border-collapse: collapse; 
        margin-top: 20px;
    }
    th, td { 
        padding: 12px; 
        text-align: left; 
        border-bottom: 1px solid #ddd; 
    }
    th { 
        background-color: #f2f2f2; 
        font-weight: bold;
    }
    tr:hover { 
        background-color: #f5f5f5; 
    }
    .product-image { 
        max-width: 100px; 
        max-height: 100px; 
    }
    .status { 
        padding: 4px 8px; 
        border-radius: 4px; 
        font-size: 12px; 
        font-weight: bold;
    }
    .status-instock { 
        background-color: #d4edda; 
        color: #155724; 
    }
    .status-outstock { 
        background-color: #f8d7da; 
        color: #721c24; 
    }
    .pagination { 
        margin-top: 20px; 
        text-align: center;
    }
    .pagination a { 
        padding: 8px 16px; 
        margin: 0 4px; 
        text-decoration: none; 
        background-color: #f1f1f1; 
        border-radius: 4px;
        color: #333;
    }
    .pagination a.active { 
        background-color: #4CAF50; 
        color: white; 
    }
    .pagination a:hover:not(.active) { 
        background-color: #ddd; 
    }
    .sidebar { 
        float: left; 
        width: 200px; 
        margin-right: 20px;
    }
    .content { 
        margin-left: 220px;
    }
    .menu { 
        background-color: #fff; 
        border: 1px solid #ddd; 
        border-radius: 5px;
        padding: 15px;
    }
    .menu-item { 
        padding: 10px; 
        border-bottom: 1px solid #eee; 
    }
    .menu-item:last-child { 
        border-bottom: none; 
    }
    .menu-item a { 
        text-decoration: none; 
        color: #333;
        display: block;
    }
    .menu-item a:hover { 
        color: #4CAF50; 
    }
    .menu-item.active { 
        background-color: #f0f9ff; 
        border-left: 3px solid #4CAF50;
    }
    .search-box { 
        margin-bottom: 20px; 
        display: flex;
    }
    .search-box input { 
        flex: 1; 
        padding: 10px; 
        border: 1px solid #ddd; 
        border-radius: 4px 0 0 4px;
    }
    .search-box button { 
        padding: 10px 20px; 
        background-color: #4CAF50; 
        color: white; 
        border: none; 
        border-radius: 0 4px 4px 0;
        cursor: pointer;
    }
</style>
</head>
<body>
<div class="container">
    <!-- 头部信息 -->
    <div class="header">
        <h1>卖家管理中心</h1>
        <p>欢迎回来，<strong><%= session.getAttribute("username") %></strong> | 店铺：<strong><%= shopName %></strong></p>
        <div>
            <a href="seller_dashboard.jsp" class="btn btn-success">返回控制台</a>
            <a href="add_product.jsp?type=<%= productType %>" class="btn btn-primary">发布新商品</a>
            <a href="logout.jsp" class="btn btn-warning" style="float: right;">退出登录</a>
        </div>
    </div>

    <div class="main-content">
        <!-- 侧边栏菜单 -->
        <div class="sidebar">
            <div class="menu">
                <h3 style="margin-top: 0; color: #4CAF50;">商品管理</h3>
                <div class="menu-item <%= "books".equals(productType) ? "active" : "" %>">
                    <a href="manage_products.jsp?type=books">📚 管理图书</a>
                </div>
                <div class="menu-item <%= "electronics".equals(productType) ? "active" : "" %>">
                    <a href="manage_products.jsp?type=electronics">💻 管理数码产品</a>
                </div>
                <div class="menu-item <%= "food_drinks".equals(productType) ? "active" : "" %>">
                    <a href="manage_products.jsp?type=food_drinks">🍎 管理食品饮料</a>
                </div>
                <div class="menu-item <%= "beauty_care".equals(productType) ? "active" : "" %>">
                    <a href="manage_products.jsp?type=beauty_care">💄 管理美妆个护</a>
                </div>
                <div class="menu-item <%= "sports_outdoor".equals(productType) ? "active" : "" %>">
                    <a href="manage_products.jsp?type=sports_outdoor">🏃 管理运动户外</a>
                </div>
                
                <h3 style="margin-top: 30px; color: #2196F3;">订单管理</h3>
                <div class="menu-item">
                    <a href="seller_orders.jsp">📋 查看我的订单</a>
                </div>
            </div>
        </div>

        <!-- 主内容区 -->
        <div class="content">
            <div class="nav-tabs">
                <h2><%= pageTitle %></h2>
                <div>
                    <a href="manage_products.jsp?type=books" class="<%= "books".equals(productType) ? "active" : "" %>">图书</a>
                    <a href="manage_products.jsp?type=electronics" class="<%= "electronics".equals(productType) ? "active" : "" %>">数码</a>
                    <a href="manage_products.jsp?type=food_drinks" class="<%= "food_drinks".equals(productType) ? "active" : "" %>">食品</a>
                    <a href="manage_products.jsp?type=beauty_care" class="<%= "beauty_care".equals(productType) ? "active" : "" %>">美妆</a>
                    <a href="manage_products.jsp?type=sports_outdoor" class="<%= "sports_outdoor".equals(productType) ? "active" : "" %>">运动</a>
                </div>
            </div>

            <!-- 操作按钮 -->
            <div class="action-buttons">
                <div>
                    <a href="add_product.jsp?type=<%= productType %>" class="btn btn-primary">➕ 添加新商品</a>
                    <!-- <button onclick="exportData()" class="btn btn-success">📥 导出数据</button> -->
                </div>
                <div class="search-box">
                    <input type="text" id="searchInput" placeholder="搜索商品名称...">
                    <button onclick="searchProducts()">搜索</button>
                </div>
            </div>

            <!-- 商品列表 -->
            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <% if ("books".equals(productType)) { %>
                            <th>书名</th>
                            <th>作者</th>
                            <th>出版社</th>
                        <% } else if ("electronics".equals(productType)) { %>
                            <th>产品名称</th>
                            <th>品牌</th>
                            <th>型号</th>
                        <% } else if ("food_drinks".equals(productType)) { %>
                            <th>产品名称</th>
                            <th>净重</th>
                            <th>保质期</th>
                        <% } else if ("beauty_care".equals(productType)) { %>
                            <th>产品名称</th>
                            <th>类型</th>
                            <th>规格</th>
                        <% } else if ("sports_outdoor".equals(productType)) { %>
                            <th>产品名称</th>
                            <th>适用场景</th>
                            <th>颜色</th>
                        <% } %>
                        <th>价格</th>
                        <th>库存</th>
                        <th>操作</th>
                    </tr>
                </thead>
                <tbody>
<%
Connection conn = null;
PreparedStatement pstmt = null;
ResultSet rs = null;

try {
    ConnData objData = new ConnData();
    conn = objData.getConn();
    
    // 查询当前卖家的商品
    String sql = "SELECT * FROM " + tableName + " WHERE merchant_id = ? ORDER BY id DESC";
    pstmt = conn.prepareStatement(sql);
    pstmt.setInt(1, userId);
    rs = pstmt.executeQuery();
    
    int count = 0;
    while (rs.next()) {
        count++;
        String stockClass = rs.getInt("stock") > 0 ? "status-instock" : "status-outstock";
        String stockText = rs.getInt("stock") > 0 ? "有货(" + rs.getInt("stock") + ")" : "缺货";
%>
                    <tr class="product-row">
                        <td><%= rs.getInt("id") %></td>
                        <% if ("books".equals(productType)) { %>
                            <td><%= rs.getString("book_name") %></td>
                            <td><%= rs.getString("author") %></td>
                            <td><%= rs.getString("publisher") %></td>
                        <% } else if ("electronics".equals(productType)) { %>
                            <td><%= rs.getString("product_name") %></td>
                            <td><%= rs.getString("brand") %></td>
                            <td><%= rs.getString("model") %></td>
                        <% } else if ("food_drinks".equals(productType)) { %>
                            <td><%= rs.getString("product_name") %></td>
                            <td><%= rs.getString("net_weight") %></td>
                            <td><%= rs.getString("shelf_life") %></td>
                        <% } else if ("beauty_care".equals(productType)) { %>
                            <td><%= rs.getString("product_name") %></td>
                            <td><%= rs.getString("type") %></td>
                            <td><%= rs.getString("volume") %></td>
                        <% } else if ("sports_outdoor".equals(productType)) { %>
                            <td><%= rs.getString("product_name") %></td>
                            <td><%= rs.getString("suitable_scene") %></td>
                            <td><%= rs.getString("color") %></td>
                        <% } %>
                        <td><strong style="color: #f60;">¥<%= rs.getDouble("price") %></strong></td>
                        <td><span class="status <%= stockClass %>"><%= stockText %></span></td>
                        <td>
                            <a href="edit_product.jsp?type=<%= productType %>&id=<%= rs.getInt("id") %>" class="btn btn-warning">编辑</a>
                            <a href="delete_product.jsp?type=<%= productType %>&id=<%= rs.getInt("id") %>" 
                               class="btn btn-danger" 
                               onclick="return confirm('确定要删除这个商品吗？')">删除</a>
                            <a href="view_product.jsp?type=<%= productType %>&id=<%= rs.getInt("id") %>" class="btn btn-success">查看</a>
                        </td>
                    </tr>
<%
    }
    
    if (count == 0) {
%>
                    <tr>
                        <td colspan="8" style="text-align: center; padding: 40px;">
                            <p style="color: #999; font-size: 16px;">暂无商品数据</p>
                            <a href="add_product.jsp?type=<%= productType %>" class="btn btn-primary">发布第一个商品</a>
                        </td>
                    </tr>
<%
    }
} catch (Exception e) {
    e.printStackTrace();
%>
                    <tr>
                        <td colspan="8" style="text-align: center; color: red; padding: 20px;">
                            加载数据时出错：<%= e.getMessage() %>
                        </td>
                    </tr>
<%
} finally {
    try {
        if (rs != null) rs.close();
        if (pstmt != null) pstmt.close();
        if (conn != null) conn.close();
    } catch (Exception e) {}
}
%>
                </tbody>
            </table>

            <!-- 统计信息 -->
            <div style="margin-top: 30px; padding: 15px; background-color: #f8f9fa; border-radius: 5px;">
                <h4>商品统计</h4>
                <%
                try {
                    ConnData objData = new ConnData();
                    conn = objData.getConn();
                    
                    // 统计商品总数
                    String countSql = "SELECT COUNT(*) as total, SUM(stock) as total_stock FROM " + tableName + " WHERE merchant_id = ?";
                    pstmt = conn.prepareStatement(countSql);
                    pstmt.setInt(1, userId);
                    rs = pstmt.executeQuery();
                    
                    if (rs.next()) {
                        int totalProducts = rs.getInt("total");
                        int totalStock = rs.getInt("total_stock");
                %>
                <p>商品总数：<strong><%= totalProducts %></strong> 件</p>
                <p>库存总量：<strong><%= totalStock %></strong> 件</p>
                <p>平均库存：<strong><%= totalProducts > 0 ? totalStock / totalProducts : 0 %></strong> 件/商品</p>
                <%
                    }
                } catch (Exception e) {
                    // 忽略统计错误
                } finally {
                    try {
                        if (rs != null) rs.close();
                        if (pstmt != null) pstmt.close();
                        if (conn != null) conn.close();
                    } catch (Exception e) {}
                }
                %>
            </div>
        </div>
    </div>
</div>

<script>
//全局保存所有商品行DOM
let productRows = [];
// 页面加载完成后初始化
window.onload = function() {
    // 获取所有商品行（排除暂无数据的行）
    productRows = Array.from(document.querySelectorAll('.product-row'));
    // 绑定回车搜索
    document.getElementById('searchInput').addEventListener('keypress', function(e) {
        if (e.key === 'Enter') searchProducts();
    });
};

// 核心搜索函数（极简版）
function searchProducts() {
    const keyword = document.getElementById('searchInput').value.trim().toLowerCase();
    if (!keyword) {
        // 无关键词：显示所有商品
        productRows.forEach(row => row.style.display = '');
        alert('请输入搜索关键词');
        return;
    }
    // 有关键词：过滤匹配的商品行
    let hasMatch = false;
    productRows.forEach(row => {
        // 获取行内所有文本，转小写匹配
        const rowText = row.innerText.toLowerCase();
        if (rowText.includes(keyword)) {
            row.style.display = ''; // 显示匹配行
            hasMatch = true;
        } else {
            row.style.display = 'none'; // 隐藏不匹配行
        }
    });
    // 无匹配结果提示
    if (!hasMatch) {
        // 找到tbody，插入无结果提示（先清空原有提示）
        const tbody = document.querySelector('table tbody');
        // 移除旧的无结果提示
        const oldTip = tbody.querySelector('.no-result');
        if (oldTip) oldTip.remove();
        // 添加新提示
        const tipRow = document.createElement('tr');
        tipRow.className = 'no-result';
        tipRow.innerHTML = `<td colspan="8" style="text-align:center; padding:40px; color:#999;">
            未找到“${keyword}”相关商品
        </td>`;
        tbody.appendChild(tipRow);
    } else {
        // 有匹配结果：移除无结果提示
        const tipRow = document.querySelector('.no-result');
        if (tipRow) tipRow.remove();
    }
}
<%-- // 搜索功能
function searchProducts() {
    var searchText = document.getElementById('searchInput').value.trim();
    if (searchText) {
        // 这里可以添加AJAX搜索或者跳转到搜索页面
        alert('搜索功能：' + searchText);
        // 实际应用中，可以跳转到 search_products.jsp?type=<%= productType %>&q=' + searchText
    } else {
        alert('请输入搜索关键词');
    }
}

// 导出数据
function exportData() {
    if (confirm('确定要导出当前商品数据吗？')) {
        // 这里可以添加导出功能，例如跳转到导出Servlet
        window.location.href = 'ExportProductsServlet?type=<%= productType %>';
    }
}

// 键盘事件：按Enter搜索
document.getElementById('searchInput').addEventListener('keypress', function(e) {
    if (e.key === 'Enter') {
        searchProducts();
    }
});

// 页面加载完成后的一些初始化
window.onload = function() {
    // 可以在这里添加其他初始化代码
    console.log('<%= pageTitle %>页面加载完成');
}; --%>
</script>
</body>
</html>