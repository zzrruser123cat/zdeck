package com.servlet;

import java.io.*;
import java.sql.*;
import jakarta.servlet.*;
import jakarta.servlet.annotation.*;
import jakarta.servlet.http.*;
import com.data.ConnData;

@WebServlet("/AddProductServlet")
@MultipartConfig(
    maxFileSize = 5242880,      // 5MB
    maxRequestSize = 10485760,  // 10MB
    fileSizeThreshold = 0
)
public class AddProductServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        
        // 验证卖家登录
        HttpSession session = request.getSession();
        Integer merchantId = (Integer)session.getAttribute("user_id");
        String userType = (String)session.getAttribute("user_type");
        
        if (merchantId == null || !"seller".equals(userType)) {
            String errorMsg = java.net.URLEncoder.encode("请先登录卖家账号", "UTF-8");
            response.sendRedirect("login.jsp?error=" + errorMsg);
            return;
        }
        
        // 创建上传目录
        String uploadPath = getServletContext().getRealPath("") + "IMG/products";
        File uploadDir = new File(uploadPath);
        if (!uploadDir.exists()) {
            uploadDir.mkdirs();
        }
        
        String imagePath = null;
        try {
            // 获取上传的文件
            Part filePart = request.getPart("product_image");
            if (filePart != null && filePart.getSize() > 0) {
                // 1. 获取上传文件的原始文件名（如：food_kkkl_show.jpg）
                String originalFileName = filePart.getSubmittedFileName();
                // 过滤非法字符（防止路径注入）
                originalFileName = originalFileName.replaceAll("[\\\\/:*?\"<>|]", "");
                
                // 2. 保存文件到服务器（路径：项目根目录/IMG/products/原始文件名）
                File file = new File(uploadDir, originalFileName);
                try (InputStream input = filePart.getInputStream();
                     OutputStream output = new FileOutputStream(file)) {
                    byte[] buffer = new byte[1024];
                    int length;
                    while ((length = input.read(buffer)) > 0) {
                        output.write(buffer, 0, length);
                    }
                }
                
                // 3. 数据库存储的路径：IMG/原始文件名（如：IMG/food_kkkl_show.jpg）
                imagePath = "IMG/" + originalFileName;
            }
        } catch (Exception e) {
            String errorMsg = java.net.URLEncoder.encode("图片上传失败：" + e.getMessage(), "UTF-8");
            response.sendRedirect("add_product.jsp?error=" + errorMsg);
            return;
        }
        
        // 获取表单参数（使用自定义方法，因为multipart请求时getParameter()不工作）
        String category = getParameter(request, "category");
        String subCategory = getParameter(request, "sub_category");
        String productCode = getParameter(request, "product_code");
        String productName = getParameter(request, "product_name");
        String priceStr = getParameter(request, "price");
        String stockStr = getParameter(request, "stock");
        String description = getParameter(request, "description");
        
        // 验证必填字段
        if (category == null || productCode == null || productName == null || 
            priceStr == null || stockStr == null) {
            String errorMsg = java.net.URLEncoder.encode("请填写所有必填字段", "UTF-8");
            response.sendRedirect("add_product.jsp?error=" + errorMsg);
            return;
        }
        
        double price = 0;
        int stock = 0;
        try {
            price = Double.parseDouble(priceStr);
            stock = Integer.parseInt(stockStr);
        } catch (NumberFormatException e) {
            String errorMsg = java.net.URLEncoder.encode("价格或库存格式错误", "UTF-8");
            response.sendRedirect("add_product.jsp?error=" + errorMsg);
            return;
        }
        
        ConnData objData = new ConnData();
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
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
                pstmt.setString(5, getParameter(request, "author"));
                pstmt.setString(6, getParameter(request, "publisher"));
                pstmt.setString(7, getParameter(request, "isbn"));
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
                pstmt.setString(5, getParameter(request, "brand"));
                pstmt.setString(6, getParameter(request, "model"));
                pstmt.setDouble(7, price);
                pstmt.setInt(8, stock);
                pstmt.setString(9, imagePath);
                pstmt.setString(10, getParameter(request, "color"));
                pstmt.setString(11, description);
                pstmt.setString(12, getParameter(request, "warranty"));
                
            } else if ("food_drinks".equals(category)) {
                sql = "INSERT INTO food_drinks (merchant_id, sub_category, product_code, product_name, " +
                      "net_weight, shelf_life, price, stock, image, storage_method, description) " +
                      "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
                
                pstmt = conn.prepareStatement(sql);
                pstmt.setInt(1, merchantId);
                pstmt.setString(2, subCategory);
                pstmt.setString(3, productCode);
                pstmt.setString(4, productName);
                pstmt.setString(5, getParameter(request, "net_weight"));
                pstmt.setString(6, getParameter(request, "shelf_life"));
                pstmt.setDouble(7, price);
                pstmt.setInt(8, stock);
                pstmt.setString(9, imagePath);
                pstmt.setString(10, getParameter(request, "storage_method"));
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
                pstmt.setString(5, getParameter(request, "type"));
                pstmt.setString(6, getParameter(request, "volume"));
                pstmt.setString(7, getParameter(request, "shelf_life"));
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
                pstmt.setString(5, getParameter(request, "suitable_scene"));
                pstmt.setString(6, getParameter(request, "color"));
                pstmt.setDouble(7, price);
                pstmt.setInt(8, stock);
                pstmt.setString(9, imagePath);
                pstmt.setString(10, description);
                
            } else {
                String errorMsg = java.net.URLEncoder.encode("不支持的分类", "UTF-8");
                response.sendRedirect("add_product.jsp?error=" + errorMsg);
                return;
            }
            
            int result = pstmt.executeUpdate();
            
            if (result > 0) {
                String successMsg = java.net.URLEncoder.encode("商品发布成功！", "UTF-8");
                response.sendRedirect("add_product.jsp?success=" + successMsg);
            } else {
                String errorMsg = java.net.URLEncoder.encode("商品发布失败", "UTF-8");
                response.sendRedirect("add_product.jsp?error=" + errorMsg);
            }
            
        } catch (SQLException e) {
            // 处理唯一约束错误（重复的商品编码）
            if (e.getErrorCode() == 1062) { // MySQL唯一约束错误码
                String errorMsg = java.net.URLEncoder.encode("商品编码已存在，请使用其他编码", "UTF-8");
                response.sendRedirect("add_product.jsp?error=" + errorMsg);
            } else {
                String errorMsg = java.net.URLEncoder.encode("数据库错误：" + e.getMessage(), "UTF-8");
                response.sendRedirect("add_product.jsp?error=" + errorMsg);
            }
            e.printStackTrace();
        } catch (Exception e) {
            String errorMsg = java.net.URLEncoder.encode("系统错误：" + e.getMessage(), "UTF-8");
            response.sendRedirect("add_product.jsp?error=" + errorMsg);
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
    }
    
    // 辅助方法：从multipart请求中获取参数
    private String getParameter(HttpServletRequest request, String name) {
        String value = request.getParameter(name);
        return value != null ? value.trim() : null;
    }
}