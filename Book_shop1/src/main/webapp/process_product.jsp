<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.io.*, java.sql.*, java.util.*" %>
<%@ page import="com.data.ConnData" %>
<%
// 设置请求编码
request.setCharacterEncoding("UTF-8");

// 验证卖家登录
String userType = (String)session.getAttribute("user_type");
Integer merchantId = (Integer)session.getAttribute("user_id");

if (merchantId == null || !"seller".equals(userType)) {
    response.sendRedirect("login.jsp?error=请先登录卖家账号");
    return;
}

// 检查是否为multipart请求
String contentType = request.getContentType();
boolean isMultipart = contentType != null && contentType.toLowerCase().startsWith("multipart/");

if (!isMultipart) {
    response.sendRedirect("add_product.jsp?error=表单类型错误");
    return;
}

// 创建存储目录
String uploadPath = getServletContext().getRealPath("") + "IMG/products";
File uploadDir = new File(uploadPath);
if (!uploadDir.exists()) {
    uploadDir.mkdirs();
}

// 使用Apache Commons FileUpload（需要先添加依赖）
// 或者使用Servlet 3.0+的Part API（这里使用Part API）
String imagePath = null;
try {
    // 获取上传的文件
    Part filePart = request.getPart("product_image");
    if (filePart != null && filePart.getSize() > 0) {
        String fileName = System.currentTimeMillis() + "_" + 
                         request.getParameter("product_code").replaceAll("[^a-zA-Z0-9]", "") + ".jpg";
        
        // 保存文件
        File file = new File(uploadDir, fileName);
        try (InputStream input = filePart.getInputStream();
             OutputStream output = new FileOutputStream(file)) {
            byte[] buffer = new byte[1024];
            int length;
            while ((length = input.read(buffer)) > 0) {
                output.write(buffer, 0, length);
            }
        }
        
        // 保存相对路径
        imagePath = "IMG/products/" + fileName;
    }
} catch (Exception e) {
    response.sendRedirect("add_product.jsp?error=图片上传失败：" + e.getMessage());
    return;
}

// 获取其他表单参数
String category = request.getParameter("category");
String subCategory = request.getParameter("sub_category");
String productCode = request.getParameter("product_code");
String productName = request.getParameter("product_name");
String priceStr = request.getParameter("price");
String stockStr = request.getParameter("stock");
String description = request.getParameter("description");

// 验证必填字段
if (category == null || productCode == null || productName == null || 
    priceStr == null || stockStr == null) {
    response.sendRedirect("add_product.jsp?error=请填写所有必填字段");
    return;
}

double price = 0;
int stock = 0;
try {
    price = Double.parseDouble(priceStr);
    stock = Integer.parseInt(stockStr);
} catch (NumberFormatException e) {
    response.sendRedirect("add_product.jsp?error=价格或库存格式错误");
    return;
}

Connection conn = null;
PreparedStatement pstmt = null;

try {
    ConnData objData = new ConnData();
    conn = objData.getConn();
    
    String sql = "";
    
    // 根据分类插入到不同的表
    if ("books".equals(category)) {
        sql = "INSERT INTO books (merchant_id, sub_category, book_code, book_name, " +
              "author, publisher, isbn, price, stock, image, description) " +
              "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, merchantId);
        pstmt.setString(2, subCategory);
        pstmt.setString(3, productCode);
        pstmt.setString(4, productName);
        pstmt.setString(5, request.getParameter("author"));
        pstmt.setString(6, request.getParameter("publisher"));
        pstmt.setString(7, request.getParameter("isbn"));
        pstmt.setDouble(8, price);
        pstmt.setInt(9, stock);
        pstmt.setString(10, imagePath);
        pstmt.setString(11, description);
        
    } else if ("electronics".equals(category)) {
        sql = "INSERT INTO electronics (merchant_id, sub_category, product_code, product_name, " +
              "brand, model, price, stock, image, color, description, warranty) " +
              "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, merchantId);
        pstmt.setString(2, subCategory);
        pstmt.setString(3, productCode);
        pstmt.setString(4, productName);
        pstmt.setString(5, request.getParameter("brand"));
        pstmt.setString(6, request.getParameter("model"));
        pstmt.setDouble(7, price);
        pstmt.setInt(8, stock);
        pstmt.setString(9, imagePath);
        pstmt.setString(10, request.getParameter("color"));
        pstmt.setString(11, description);
        pstmt.setString(12, request.getParameter("warranty"));
        
    } else if ("food_drinks".equals(category)) {
        sql = "INSERT INTO food_drinks (merchant_id, sub_category, product_code, product_name, " +
              "net_weight, shelf_life, price, stock, image, storage_method, description) " +
              "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, merchantId);
        pstmt.setString(2, subCategory);
        pstmt.setString(3, productCode);
        pstmt.setString(4, productName);
        pstmt.setString(5, request.getParameter("net_weight"));
        pstmt.setString(6, request.getParameter("shelf_life"));
        pstmt.setDouble(7, price);
        pstmt.setInt(8, stock);
        pstmt.setString(9, imagePath);
        pstmt.setString(10, request.getParameter("storage_method"));
        pstmt.setString(11, description);
        
    } else if ("beauty_care".equals(category)) {
        sql = "INSERT INTO beauty_care (merchant_id, sub_category, product_code, product_name, " +
              "type, volume, shelf_life, price, stock, image, description) " +
              "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, merchantId);
        pstmt.setString(2, subCategory);
        pstmt.setString(3, productCode);
        pstmt.setString(4, productName);
        pstmt.setString(5, request.getParameter("type"));
        pstmt.setString(6, request.getParameter("volume"));
        pstmt.setString(7, request.getParameter("shelf_life"));
        pstmt.setDouble(8, price);
        pstmt.setInt(9, stock);
        pstmt.setString(10, imagePath);
        pstmt.setString(11, description);
        
    } else if ("sports_outdoor".equals(category)) {
        sql = "INSERT INTO sports_outdoor (merchant_id, sub_category, product_code, product_name, " +
              "suitable_scene, color, price, stock, image, description) " +
              "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, merchantId);
        pstmt.setString(2, subCategory);
        pstmt.setString(3, productCode);
        pstmt.setString(4, productName);
        pstmt.setString(5, request.getParameter("suitable_scene"));
        pstmt.setString(6, request.getParameter("color"));
        pstmt.setDouble(7, price);
        pstmt.setInt(8, stock);
        pstmt.setString(9, imagePath);
        pstmt.setString(10, description);
        
    } else {
        response.sendRedirect("add_product.jsp?error=不支持的分类");
        return;
    }
    
    int result = pstmt.executeUpdate();
    
    if (result > 0) {
        response.sendRedirect("add_product.jsp?success=商品发布成功！");
    } else {
        response.sendRedirect("add_product.jsp?error=商品发布失败");
    }
    
} catch (SQLException e) {
    // 处理唯一约束错误（重复的商品编码）
    if (e.getErrorCode() == 1062) {
        response.sendRedirect("add_product.jsp?error=商品编码已存在，请使用其他编码");
    } else {
        response.sendRedirect("add_product.jsp?error=数据库错误：" + e.getMessage());
    }
    e.printStackTrace();
} catch (Exception e) {
    response.sendRedirect("add_product.jsp?error=系统错误：" + e.getMessage());
    e.printStackTrace();
} finally {
    // 清理资源
    try {
        if (pstmt != null) pstmt.close();
        if (conn != null) conn.close();
    } catch (SQLException e) {
        e.printStackTrace();
    }
}
%>