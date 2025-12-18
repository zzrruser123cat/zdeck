<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,com.data.ConnData" %>
<%
String category = request.getParameter("category");
if (category == null) category = "books";

String categoryName = "";
switch(category) {
    case "books": categoryName = "图书音像"; break;
    case "electronics": categoryName = "数码电子"; break;
    case "food_drinks": categoryName = "食品饮料"; break;
    case "beauty_care": categoryName = "美妆护肤"; break;
    case "sports_outdoor": categoryName = "运动户外"; break;
    default: categoryName = "商品";
}
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title><%= categoryName %></title>
<style>
    /* 全局重置+基础样式 */
    * {
        margin: 0;
        padding: 0;
        box-sizing: border-box;
        font-family: "Inter", "微软雅黑", sans-serif;
    }
    body {
        background: #f8f9fa;
        padding: 24px;
        min-height: 100vh;
        color: #333;
    }
    /* 容器 - 极简留白+轻微阴影 */
    .container {
        max-width: 1280px;
        margin: 0 auto;
        background: #ffffff;
        padding: 36px;
        border-radius: 16px;
        box-shadow: 0 2px 12px rgba(0, 0, 0, 0.04);
    }
    /* 标题 - 极简粗体+无装饰线 */
    h1 {
        font-size: 24px;
        font-weight: 600;
        color: #2d3748;
        margin-bottom: 28px;
        letter-spacing: -0.2px;
    }
    /* 分类导航 - 极简横向布局 */
    .category-nav {
        margin: 0 0 32px 0;
        display: flex;
        gap: 4px;
        flex-wrap: wrap;
    }
    .category-nav a {
        color: #718096;
        text-decoration: none;
        padding: 8px 16px;
        border-radius: 8px;
        font-size: 14px;
        transition: all 0.2s ease;
    }
    .category-nav a:hover {
        color: #4a5568;
        background: #f7fafc;
    }
    .category-nav a.active {
        color: #2b6cb0;
        background: #ebf8ff;
        font-weight: 500;
    }
    /* 商品表格 - 带图片的新样式 */
    table {
        width: 100%;
        border-collapse: collapse;
        margin: 8px 0 32px 0;
        font-size: 14px;
    }
    th {
        padding: 16px 12px;
        text-align: left;
        font-weight: 500;
        color: #4a5568;
        background: #fafafa;
        border-bottom: 2px solid #f2f2f2;
    }
    td {
        padding: 16px 12px;
        color: #2d3748;
        border-bottom: 1px solid #f7f7f7;
        vertical-align: middle;
    }
    tr:hover td {
        background: #fafafa;
    }
    /* 商品图片样式 */
    .product-img {
        width: 80px;
        height: 80px;
        object-fit: cover;
        border-radius: 8px;
        border: 1px solid #e5e7eb;
    }
    /* 操作按钮 - 极简扁平设计 */
    .btn-detail {
        color: #2b6cb0;
        text-decoration: none;
        padding: 6px 12px;
        border-radius: 6px;
        font-size: 13px;
        background: #ebf8ff;
        transition: all 0.2s;
        display: inline-block;
        margin: 2px 0;
    }
    .btn-detail:hover {
        background: #e2e8f0;
        color: #2c5282;
    }
    /* 添加到购物车按钮 - 修改样式 */
    .btn-cart {
        color: #059669;
        text-decoration: none;
        padding: 6px 12px;
        border-radius: 6px;
        font-size: 13px;
        background: #f0fdf4;
        border: 1px solid #bbf7d0;
        cursor: pointer;
        transition: all 0.2s;
        display: inline-block;
        margin: 2px 0;
    }
    .btn-cart:hover {
        background: #dcfce7;
        color: #047857;
    }
    /* 返回按钮 - 极简圆角 */
    .btn-back {
        display: inline-block;
        color: #2d3748;
        text-decoration: none;
        padding: 10px 20px;
        border-radius: 8px;
        font-size: 14px;
        background: #f7fafc;
        transition: all 0.2s;
    }
    .btn-back:hover {
        background: #edf2f7;
        color: #2b6cb0;
    }
    /* 空数据提示 - 极简居中 */
    .error-tip {
        padding: 48px 0;
        color: #718096;
        text-align: center;
        font-size: 14px;
        background: #fafafa;
        border-radius: 8px;
    }
    /* 购物车表单样式 */
    .cart-form {
        display: inline;
    }
    .cart-form input[type="hidden"] {
        display: none;
    }
    /* 响应式适配 */
    @media (max-width: 768px) {
        .container {
            padding: 20px;
        }
        th, td {
            padding: 12px 8px;
        }
        .category-nav {
            gap: 2px;
        }
        .category-nav a {
            padding: 6px 12px;
        }
        .product-img {
            width: 60px;
            height: 60px;
        }
    }
</style>
</head>
<body>
    <div class="container">
        <h1><%= categoryName %> 商品列表</h1>

        <!-- 分类导航 -->
        <div class="category-nav">
            <a href="browse_products.jsp?category=books" <%= "books".equals(category) ? "class='active'" : "" %>>图书</a>
            <a href="browse_products.jsp?category=electronics" <%= "electronics".equals(category) ? "class='active'" : "" %>>数码</a>
            <a href="browse_products.jsp?category=food_drinks" <%= "food_drinks".equals(category) ? "class='active'" : "" %>>食品</a>
            <a href="browse_products.jsp?category=beauty_care" <%= "beauty_care".equals(category) ? "class='active'" : "" %>>美妆</a>
            <a href="browse_products.jsp?category=sports_outdoor" <%= "sports_outdoor".equals(category) ? "class='active'" : "" %>>运动</a>
        </div>

        <%
        ConnData objData = new ConnData();
        objData.getConn();
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            boolean hasData = true;
            
            // 图书音像
            if ("books".equals(category)) {
                String sql = "SELECT * FROM books";
                pstmt = objData.getPsmt(sql);
                rs = pstmt.executeQuery();
        %>
        <table>
            <tr>
                <th>图片</th>
                <th>书名</th>
                <th>作者</th>
                <th>出版社</th>
                <th>价格</th>
                <th>库存</th>
                <th>操作</th>
            </tr>
        <%
                if (!rs.next()) {
                    hasData = false;
                } else {
                    do {
                        String imagePath = rs.getString("image");
                        // 如果image字段为空，使用默认图片
                        if (imagePath == null || imagePath.trim().isEmpty()) {
                            imagePath = "IMG/default_product.jpg";
                        }
                        
                        String bookName = rs.getString("book_name");
                        if (bookName == null) bookName = "";
                        String author = rs.getString("author");
                        if (author == null) author = "";
                        String publisher = rs.getString("publisher");
                        if (publisher == null) publisher = "";
        %>
            <tr>
                <td><img src="<%= imagePath %>" class="product-img" alt="<%= bookName %>"></td>
                <td><%= bookName %></td>
                <td><%= author %></td>
                <td><%= publisher %></td>
                <td><%= rs.getDouble("price") %>元</td>
                <td><%= rs.getInt("stock") %></td>
                <td>
                    <a href="product_detail.jsp?type=books&id=<%= rs.getInt("id") %>" class="btn-detail">查看详情</a><br>
                    <!-- 修改：使用表单提交到购物车 -->
                    <form action="add_to_cart.jsp" method="post" class="cart-form">
                        <input type="hidden" name="product_type" value="books">
                        <input type="hidden" name="product_id" value="<%= rs.getInt("id") %>">
                        <input type="hidden" name="product_name" value="<%= bookName %>">
                        <input type="hidden" name="product_price" value="<%= rs.getDouble("price") %>">
                        <input type="hidden" name="quantity" value="1">
                        <button type="submit" class="btn-cart">加入购物车</button>
                    </form>
                </td>
            </tr>
        <%
                    } while (rs.next());
                }
            } 
            // 数码电子
            else if ("electronics".equals(category)) {
                String sql = "SELECT * FROM electronics";
                pstmt = objData.getPsmt(sql);
                rs = pstmt.executeQuery();
        %>
        <table>
            <tr>
                <th>图片</th>
                <th>产品名称</th>
                <th>品牌</th>
                <th>型号</th>
                <th>价格</th>
                <th>库存</th>
                <th>操作</th>
            </tr>
        <%
                if (!rs.next()) {
                    hasData = false;
                } else {
                    do {
                        String imagePath = rs.getString("image");
                        if (imagePath == null || imagePath.trim().isEmpty()) {
                            imagePath = "IMG/default_product.jpg";
                        }
                        
                        String productName = rs.getString("product_name");
                        if (productName == null) productName = "";
                        String brand = rs.getString("brand");
                        if (brand == null) brand = "";
                        String model = rs.getString("model");
                        if (model == null) model = "";
        %>
            <tr>
                <td><img src="<%= imagePath %>" class="product-img" alt="<%= productName %>"></td>
                <td><%= productName %></td>
                <td><%= brand %></td>
                <td><%= model %></td>
                <td><%= rs.getDouble("price") %>元</td>
                <td><%= rs.getInt("stock") %></td>
                <td>
                    <a href="product_detail.jsp?type=electronics&id=<%= rs.getInt("id") %>" class="btn-detail">查看详情</a><br>
                    <form action="add_to_cart.jsp" method="post" class="cart-form">
                        <input type="hidden" name="product_type" value="electronics">
                        <input type="hidden" name="product_id" value="<%= rs.getInt("id") %>">
                        <input type="hidden" name="product_name" value="<%= productName %>">
                        <input type="hidden" name="product_price" value="<%= rs.getDouble("price") %>">
                        <input type="hidden" name="quantity" value="1">
                        <button type="submit" class="btn-cart">加入购物车</button>
                    </form>
                </td>
            </tr>
        <%
                    } while (rs.next());
                }
            } 
            // 食品饮料
            else if ("food_drinks".equals(category)) {
                String sql = "SELECT * FROM food_drinks";
                pstmt = objData.getPsmt(sql);
                rs = pstmt.executeQuery();
        %>
        <table>
            <tr>
                <th>图片</th>
                <th>产品名称</th>
                <th>净重</th>
                <th>保质期</th>
                <th>价格</th>
                <th>库存</th>
                <th>操作</th>
            </tr>
        <%
                if (!rs.next()) {
                    hasData = false;
                } else {
                    do {
                        String imagePath = rs.getString("image");
                        if (imagePath == null || imagePath.trim().isEmpty()) {
                            imagePath = "IMG/default_product.jpg";
                        }
                        
                        String productName = rs.getString("product_name");
                        if (productName == null) productName = "";
                        String netWeight = rs.getString("net_weight");
                        if (netWeight == null) netWeight = "";
                        String shelfLife = rs.getString("shelf_life");
                        if (shelfLife == null) shelfLife = "";
        %>
            <tr>
                <td><img src="<%= imagePath %>" class="product-img" alt="<%= productName %>"></td>
                <td><%= productName %></td>
                <td><%= netWeight %></td>
                <td><%= shelfLife %></td>
                <td><%= rs.getDouble("price") %>元</td>
                <td><%= rs.getInt("stock") %></td>
                <td>
                    <a href="product_detail.jsp?type=food_drinks&id=<%= rs.getInt("id") %>" class="btn-detail">查看详情</a><br>
                    <form action="add_to_cart.jsp" method="post" class="cart-form">
                        <input type="hidden" name="product_type" value="food_drinks">
                        <input type="hidden" name="product_id" value="<%= rs.getInt("id") %>">
                        <input type="hidden" name="product_name" value="<%= productName %>">
                        <input type="hidden" name="product_price" value="<%= rs.getDouble("price") %>">
                        <input type="hidden" name="quantity" value="1">
                        <button type="submit" class="btn-cart">加入购物车</button>
                    </form>
                </td>
            </tr>
        <%
                    } while (rs.next());
                }
            } 
            // 美妆个护
            else if ("beauty_care".equals(category)) {
                String sql = "SELECT * FROM beauty_care";
                pstmt = objData.getPsmt(sql);
                rs = pstmt.executeQuery();
        %>
        <table>
            <tr>
                <th>图片</th>
                <th>产品名称</th>
                <th>类型</th>
                <th>规格</th>
                <th>保质期</th>
                <th>价格</th>
                <th>库存</th>
                <th>操作</th>
            </tr>
        <%
                if (!rs.next()) {
                    hasData = false;
                } else {
                    do {
                        String imagePath = rs.getString("image");
                        if (imagePath == null || imagePath.trim().isEmpty()) {
                            imagePath = "IMG/default_product.jpg";
                        }
                        
                        String productName = rs.getString("product_name");
                        if (productName == null) productName = "";
                        String type = rs.getString("type");
                        if (type == null) type = "";
                        String volume = rs.getString("volume");
                        if (volume == null) volume = "";
                        String shelfLife = rs.getString("shelf_life");
                        if (shelfLife == null) shelfLife = "";
        %>
            <tr>
                <td><img src="<%= imagePath %>" class="product-img" alt="<%= productName %>"></td>
                <td><%= productName %></td>
                <td><%= type %></td>
                <td><%= volume %></td>
                <td><%= shelfLife %></td>
                <td><%= rs.getDouble("price") %>元</td>
                <td><%= rs.getInt("stock") %></td>
                <td>
                    <a href="product_detail.jsp?type=beauty_care&id=<%= rs.getInt("id") %>" class="btn-detail">查看详情</a><br>
                    <form action="add_to_cart.jsp" method="post" class="cart-form">
                        <input type="hidden" name="product_type" value="beauty_care">
                        <input type="hidden" name="product_id" value="<%= rs.getInt("id") %>">
                        <input type="hidden" name="product_name" value="<%= productName %>">
                        <input type="hidden" name="product_price" value="<%= rs.getDouble("price") %>">
                        <input type="hidden" name="quantity" value="1">
                        <button type="submit" class="btn-cart">加入购物车</button>
                    </form>
                </td>
            </tr>
        <%
                    } while (rs.next());
                }
            } 
            // 运动户外
            else if ("sports_outdoor".equals(category)) {
                String sql = "SELECT * FROM sports_outdoor";
                pstmt = objData.getPsmt(sql);
                rs = pstmt.executeQuery();
        %>
        <table>
            <tr>
                <th>图片</th>
                <th>产品名称</th>
                <th>适用场景</th>
                <th>颜色</th>
                <th>价格</th>
                <th>库存</th>
                <th>操作</th>
            </tr>
        <%
                if (!rs.next()) {
                    hasData = false;
                } else {
                    do {
                        String imagePath = rs.getString("image");
                        if (imagePath == null || imagePath.trim().isEmpty()) {
                            imagePath = "IMG/default_product.jpg";
                        }
                        
                        String productName = rs.getString("product_name");
                        if (productName == null) productName = "";
                        String suitableScene = rs.getString("suitable_scene");
                        if (suitableScene == null) suitableScene = "";
                        String color = rs.getString("color");
                        if (color == null) color = "";
        %>
            <tr>
                <td><img src="<%= imagePath %>" class="product-img" alt="<%= productName %>"></td>
                <td><%= productName %></td>
                <td><%= suitableScene %></td>
                <td><%= color %></td>
                <td><%= rs.getDouble("price") %>元</td>
                <td><%= rs.getInt("stock") %></td>
                <td>
                    <a href="product_detail.jsp?type=sports_outdoor&id=<%= rs.getInt("id") %>" class="btn-detail">查看详情</a><br>
                    <form action="add_to_cart.jsp" method="post" class="cart-form">
                        <input type="hidden" name="product_type" value="sports_outdoor">
                        <input type="hidden" name="product_id" value="<%= rs.getInt("id") %>">
                        <input type="hidden" name="product_name" value="<%= productName %>">
                        <input type="hidden" name="product_price" value="<%= rs.getDouble("price") %>">
                        <input type="hidden" name="quantity" value="1">
                        <button type="submit" class="btn-cart">加入购物车</button>
                    </form>
                </td>
            </tr>
        <%
                    } while (rs.next());
                }
            } else {
                hasData = false;
            }

            if (!hasData) {
        %>
                <tr><td colspan="100%" class="error-tip">暂无该分类的商品数据</td></tr>
        <%
            }
        %>
        </table>
        <%
        } catch (Exception e) {
        %>
            <div class="error-tip">错误：<%= e.getMessage() %></div>
        <%
            e.printStackTrace();
        } finally {
            try {
                if (rs != null) rs.close();
                if (pstmt != null) pstmt.close();
                objData.close();
            } catch (Exception e) {}
        }
        %>

        <p><a href="buyer_home.jsp" class="btn-back">返回首页</a></p>
    </div>
</body>
</html>