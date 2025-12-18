package com.filter;

import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.IOException;

public class LoginFilter implements Filter {
    
    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {
        
        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;
        HttpSession session = request.getSession(false);
        
        String uri = request.getRequestURI();
        String contextPath = request.getContextPath();
        
        // 排除不需要登录验证的路径
        if (uri.endsWith("login.jsp") ||
        	    uri.endsWith("Login") ||        // 关键修正：放行 /Login
        	    uri.endsWith("LoginServlet") ||
        	    uri.endsWith(".css") ||
        	    uri.endsWith(".js") ||
        	    uri.endsWith(".png") ||
        	    uri.endsWith(".jpg") ||
        	    uri.endsWith("register.jsp") ||
        	    uri.endsWith("RegisterServlet") ||
        	    uri.equals(contextPath + "/") ||
        	    uri.contains("/public/") ||
        	    uri.contains("/IMG/")) {        // 建议也放行图片目录
        	    chain.doFilter(request, response);
        	    return;
        	}
        
        // 检查用户是否已登录
        boolean loggedIn = session != null &&
                session.getAttribute("user_id") != null; // 关键修正：检查 user_id

if (loggedIn) {
  chain.doFilter(request, response);
} else {
  // 3. 修复中文编码：对重定向参数进行URL编码
  String encodedMessage = java.net.URLEncoder.encode("请先登录", "UTF-8");
  response.sendRedirect(contextPath + "/login.jsp?error=" + encodedMessage);
}
    }
    
    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        // 初始化代码
    }
    
    @Override
    public void destroy() {
        // 清理代码
    }
}