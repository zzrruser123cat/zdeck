<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,com.data.ConnData" %>
<%
String productType = request.getParameter("type");
String productId = request.getParameter("id");

if (productType == null || productId == null) {
    response.sendRedirect("browse_products.jsp");
    return;
}

// 先查询商品图片（复用browse_products的逻辑）
String imagePath = "IMG/default_product.jpg"; // 默认图片
String productName = "";
double productPrice = 0.0;
int productStock = 0;
// 临时存储商品信息（后续渲染用）
String productInfo = "";

// 提前初始化session参数，避免null
session.setAttribute("product_type", productType);
session.setAttribute("product_id", productId);
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>商品详情</title>
<style>
/* 全局样式，对齐browse_products的风格 */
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
.container {
    max-width: 1280px;
    margin: 0 auto;
    background: #ffffff;
    padding: 36px;
    border-radius: 16px;
    box-shadow: 0 2px 12px rgba(0, 0, 0, 0.04);
}
/* 详情页布局：左侧图片区 + 右侧信息区 */
.detail-wrap {
    display: flex;
    gap: 40px;
    align-items: flex-start;
}
/* 左侧图片区 */
.img-area {
    flex: 1;
    min-width: 300px;
}
.main-img {
    width: 100%;
    border-radius: 12px;
    border: 1px solid #e5e7eb;
    margin-bottom: 16px;
}
/* 右侧信息区 */
.info-area {
    flex: 1.5;
    min-width: 400px;
}
.info-area h1 {
    font-size: 28px;
    font-weight: 600;
    color: #2d3748;
    margin-bottom: 20px;
}
.info-list {
    font-size: 16px;
    color: #4a5568;
    line-height: 2.2;
    margin-bottom: 30px;
    border-bottom: 1px solid #f2f2f2;
    padding-bottom: 20px;
}
.info-list span {
    color: #2d3748;
    font-weight: 500;
}
/* 购买区域样式 */
.buy-area {
    background: #fafafa;
    padding: 24px;
    border-radius: 12px;
    margin-bottom: 30px;
}
.price-wrap {
    font-size: 24px;
    color: #e53e3e;
    font-weight: 700;
    margin-bottom: 20px;
}
.price-wrap del {
    font-size: 16px;
    color: #718096;
    font-weight: normal;
    margin-left: 10px;
}
.quantity-wrap {
    margin-bottom: 20px;
    display: flex;
    align-items: center;
    gap: 10px;
}
.quantity-wrap label {
    font-size: 16px;
    color: #4a5568;
}
.quantity-btn {
    width: 32px;
    height: 32px;
    border: 1px solid #e5e7eb;
    background: #fff;
    border-radius: 6px;
    cursor: pointer;
    font-size: 16px;
}
.quantity-input {
    width: 60px;
    height: 32px;
    border: 1px solid #e5e7eb;
    border-radius: 6px;
    text-align: center;
    font-size: 16px;
}
.add-cart-btn {
    width: 100%;
    height: 48px;
    background: #2b6cb0;
    color: #fff;
    border: none;
    border-radius: 8px;
    font-size: 18px;
    font-weight: 500;
    cursor: pointer;
    transition: background 0.2s;
}
.add-cart-btn:hover {
    background: #2c5282;
}
/* 功能按钮区 */
.func-btn-area {
    display: flex;
    gap: 16px;
}
.func-btn {
    flex: 1;
    height: 40px;
    border: 1px solid #e5e7eb;
    background: #f7fafc;
    border-radius: 8px;
    font-size: 14px;
    color: #4a5568;
    cursor: pointer;
    transition: all 0.2s;
}
.func-btn:hover {
    background: #edf2f7;
    color: #2b6cb0;
}
/* 响应式适配 */
@media (max-width: 768px) {
    .detail-wrap {
        flex-direction: column;
        gap: 20px;
    }
    .img-area, .info-area {
        min-width: 100%;
    }
    .func-btn-area {
        flex-direction: column;
    }
}
</style>
<script>
function increaseQuantity() {
    var quantityInput = document.getElementById('quantity');
    var currentValue = parseInt(quantityInput.value);
    quantityInput.value = currentValue + 1;
}
function decreaseQuantity() {
    var quantityInput = document.getElementById('quantity');
    var currentValue = parseInt(quantityInput.value);
    if (currentValue > 1) {
        quantityInput.value = currentValue - 1;
    }
}
// 确保数量输入有效
document.addEventListener('DOMContentLoaded', function() {
    var quantityInput = document.getElementById('quantity');
    quantityInput.addEventListener('change', function() {
        var value = parseInt(this.value);
        if (isNaN(value) || value < 1) {
            this.value = 1;
        }
    });
});
</script>
</head>
<body>
<div class="container">
    <div class="detail-wrap">
        <!-- 左侧：商品图片区 -->
        <div class="img-area">
            <%
            // 查询商品图片（复用browse_products的逻辑）
            ConnData objData = new ConnData();
            objData.getConn();
            PreparedStatement pstmt = null;
            ResultSet rs = null;
            try {
                String sql = "";
                // 根据分类拼接查询SQL（获取image字段）
                if ("books".equals(productType)) {
                    sql = "SELECT image, book_name, price, stock FROM books WHERE id=?";
                } else if ("electronics".equals(productType)) {
                    sql = "SELECT image, product_name, price, stock FROM electronics WHERE id=?";
                } else if ("food_drinks".equals(productType)) {
                    sql = "SELECT image, product_name, price, stock FROM food_drinks WHERE id=?";
                } else if ("beauty_care".equals(productType)) {
                    sql = "SELECT image, product_name, price, stock FROM beauty_care WHERE id=?";
                } else if ("sports_outdoor".equals(productType)) {
                    sql = "SELECT image, product_name, price, stock FROM sports_outdoor WHERE id=?";
                } else {
                    sql = "";
                }
                if (!sql.isEmpty()) {
                    pstmt = objData.getPsmt(sql);
                    pstmt.setInt(1, Integer.parseInt(productId));
                    rs = pstmt.executeQuery();
                    if (rs.next()) {
                        // 获取图片路径
                        String dbImagePath = rs.getString("image");
                        if (dbImagePath != null && !dbImagePath.trim().isEmpty()) {
                            imagePath = dbImagePath;
                        }
                        // 获取商品名称、价格、库存（后续用）
                        if ("books".equals(productType)) {
                            productName = rs.getString("book_name");
                        } else {
                            productName = rs.getString("product_name");
                        }
                        productPrice = rs.getDouble("price");
                        productStock = rs.getInt("stock");
                        
                        // 覆盖session参数，确保非null
                        session.setAttribute("product_name", productName);
                        session.setAttribute("product_price", productPrice);
                    }
                }
            } catch (Exception e) {
                out.print("图片加载错误：" + e.getMessage());
            } finally {
                try {
                    if (rs != null) rs.close();
                    if (pstmt != null) pstmt.close();
                    objData.close();
                } catch (Exception e) {}
            }
            %>
            <img src="<%= imagePath %>" class="main-img" alt="<%= productName %>">
            <!-- 可添加缩略图轮播（这里先简化） -->
        </div>

        <!-- 右侧：商品信息+功能区 -->
        <div class="info-area">
            <h1><%= productName %></h1>

            <!-- 商品信息列表 -->
            <div class="info-list">
                <%
                // 重新查询商品详细信息（复用原逻辑）
                objData = new ConnData();
                objData.getConn();
                pstmt = null;
                rs = null;
                try {
                    if ("books".equals(productType)) {
                        String sql = "SELECT * FROM books WHERE id=?";
                        pstmt = objData.getPsmt(sql);
                        pstmt.setInt(1, Integer.parseInt(productId));
                        rs = pstmt.executeQuery();
                        if (rs.next()) {
                            productInfo += "<p><span>书名：</span>" + rs.getString("book_name") + "</p>";
                            productInfo += "<p><span>作者：</span>" + rs.getString("author") + "</p>";
                            productInfo += "<p><span>出版社：</span>" + rs.getString("publisher") + "</p>";
                            productInfo += "<p><span>描述：</span>" + rs.getString("description") + "</p>";
                            // 再次确认session参数非null
                            session.setAttribute("product_type", "books");
                            session.setAttribute("product_id", rs.getInt("id"));
                            session.setAttribute("product_name", rs.getString("book_name"));
                            session.setAttribute("product_price", rs.getDouble("price"));
                        }
                    } else if ("electronics".equals(productType)) {
                        String sql = "SELECT * FROM electronics WHERE id=?";
                        pstmt = objData.getPsmt(sql);
                        pstmt.setInt(1, Integer.parseInt(productId));
                        rs = pstmt.executeQuery();
                        if (rs.next()) {
                            productInfo += "<p><span>品牌：</span>" + rs.getString("brand") + "</p>";
                            productInfo += "<p><span>型号：</span>" + rs.getString("model") + "</p>";
                            productInfo += "<p><span>颜色：</span>" + rs.getString("color") + "</p>";
                            productInfo += "<p><span>保修：</span>" + rs.getString("warranty") + "</p>";
                            productInfo += "<p><span>描述：</span>" + rs.getString("description") + "</p>";
                            session.setAttribute("product_type", "electronics");
                            session.setAttribute("product_id", rs.getInt("id"));
                            session.setAttribute("product_name", rs.getString("product_name"));
                            session.setAttribute("product_price", rs.getDouble("price"));
                        }
                    } else if ("food_drinks".equals(productType)) {
                        String sql = "SELECT * FROM food_drinks WHERE id=?";
                        pstmt = objData.getPsmt(sql);
                        pstmt.setInt(1, Integer.parseInt(productId));
                        rs = pstmt.executeQuery();
                        if (rs.next()) {
                            productInfo += "<p><span>净含量：</span>" + rs.getString("net_weight") + "</p>";
                            productInfo += "<p><span>保质期：</span>" + rs.getString("shelf_life") + "</p>";
                            productInfo += "<p><span>存储方式：</span>" + rs.getString("storage_method") + "</p>";
                            productInfo += "<p><span>描述：</span>" + rs.getString("description") + "</p>";
                            session.setAttribute("product_type", "food_drinks");
                            session.setAttribute("product_id", rs.getInt("id"));
                            session.setAttribute("product_name", rs.getString("product_name"));
                            session.setAttribute("product_price", rs.getDouble("price"));
                        }
                    } else if ("beauty_care".equals(productType)) {
                        String sql = "SELECT * FROM beauty_care WHERE id=?";
                        pstmt = objData.getPsmt(sql);
                        pstmt.setInt(1, Integer.parseInt(productId));
                        rs = pstmt.executeQuery();
                        if (rs.next()) {
                            productInfo += "<p><span>类型：</span>" + rs.getString("type") + "</p>";
                            productInfo += "<p><span>容量：</span>" + rs.getString("volume") + "</p>";
                            productInfo += "<p><span>保质期：</span>" + rs.getString("shelf_life") + "</p>";
                            productInfo += "<p><span>描述：</span>" + rs.getString("description") + "</p>";
                            session.setAttribute("product_type", "beauty_care");
                            session.setAttribute("product_id", rs.getInt("id"));
                            session.setAttribute("product_name", rs.getString("product_name"));
                            session.setAttribute("product_price", rs.getDouble("price"));
                        }
                    } else if ("sports_outdoor".equals(productType)) {
                        String sql = "SELECT * FROM sports_outdoor WHERE id=?";
                        pstmt = objData.getPsmt(sql);
                        pstmt.setInt(1, Integer.parseInt(productId));
                        rs = pstmt.executeQuery();
                        if (rs.next()) {
                            productInfo += "<p><span>适用场景：</span>" + rs.getString("suitable_scene") + "</p>";
                            productInfo += "<p><span>颜色：</span>" + rs.getString("color") + "</p>";
                            productInfo += "<p><span>描述：</span>" + rs.getString("description") + "</p>";
                            session.setAttribute("product_type", "sports_outdoor");
                            session.setAttribute("product_id", rs.getInt("id"));
                            session.setAttribute("product_name", rs.getString("product_name"));
                            session.setAttribute("product_price", rs.getDouble("price"));
                        }
                    }
                    // 输出商品信息
                    out.print(productInfo);
                } catch (Exception e) {
                    out.print("<p style='color:red;'>商品信息获取失败</p>");
                } finally {
                    try {
                        if (rs != null) rs.close();
                        if (pstmt != null) pstmt.close();
                        objData.close();
                    } catch (Exception e) {}
                }
                %>
            </div>

            <!-- 购买区域 -->
            <div class="buy-area">
                <div class="price-wrap">
                    ¥<%= productPrice %>
                    <!-- 可添加原价（这里简化） -->
                </div>
                <div class="quantity-wrap">
                    <label>购买数量：</label>
                    <input type="button" value="-" onclick="decreaseQuantity()" class="quantity-btn">
                    <!-- 修正：id和name统一为quantity，确保表单能获取到值 -->
                    <input type="text" name="quantity" value="1" size="3" id="quantity" class="quantity-input">
                    <input type="button" value="+" onclick="increaseQuantity()" class="quantity-btn">
                    <span style="color:#718096; margin-left:10px;">库存：<%= productStock %>件</span>
                </div>
                <!-- 加入购物车表单：补充所有参数，确保非null -->
                <form action="add_to_cart.jsp" method="post">
                    <input type="hidden" name="product_type" value="<%= productType %>">
                    <input type="hidden" name="product_id" value="<%= productId %>">
                    <input type="hidden" name="product_name" value="<%= productName %>">
                    <input type="hidden" name="product_price" value="<%= productPrice %>">
                    <!-- 关键：添加quantity隐藏域，值和输入框同步（或直接用输入框的name传递） -->
                    <input type="hidden" name="quantity" id="form_quantity" value="1">
                    <!-- 提交前同步输入框值到隐藏域 -->
                    <button type="submit" class="add-cart-btn" onclick="document.getElementById('form_quantity').value = document.getElementById('quantity').value;">加入购物车</button>
                </form>
            </div>

            <!-- 功能按钮区（返回列表、返回首页等） -->
            <div class="func-btn-area">
                <a href="browse_products.jsp?category=<%= productType %>" style="text-decoration:none;">
                    <button class="func-btn">返回商品列表</button>
                </a>
                <a href="buyer_home.jsp" style="text-decoration:none;">
                    <button class="func-btn">返回首页</button>
                </a>
            </div>
        </div>
    </div>
</div>
</body>
</html>