package com.gzlg.slms.controller.reader;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.entity.Reader;
import com.gzlg.slms.service.ReaderService;
import com.gzlg.slms.service.impl.ReaderServiceImpl;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;

/**
 * 读者注册
 */
@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    private final ReaderService readerService = new ReaderServiceImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/register.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        String name = request.getParameter("name");
        String phone = request.getParameter("phone");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        String gender = request.getParameter("gender");
        String college = request.getParameter("college");
        String email = request.getParameter("email");

        // 基本非空与格式校验
        if (name == null || name.trim().isEmpty()) {
            forwardWithMsg(request, response, "请输入姓名");
            return;
        }
        if (phone == null || !phone.matches("\\d{11}")) {
            forwardWithMsg(request, response, "请输入正确的11位手机号");
            return;
        }
        if (password == null || !password.equals(confirmPassword)) {
            forwardWithMsg(request, response, "两次输入的密码不一致");
            return;
        }
        if (college == null || college.trim().isEmpty()) {
            forwardWithMsg(request, response, "请选择学院");
            return;
        }

        Reader reader = new Reader();
        reader.setName(name.trim());
        reader.setPhone(phone);
        reader.setPassword(password);
        reader.setGender(gender == null || gender.trim().isEmpty() ? "男" : gender);
        reader.setCollege(college.trim());
        reader.setEmail(email == null || email.trim().isEmpty() ? null : email.trim());

        Result result = readerService.register(reader);
        if (result.isSuccess()) {
            // 注册成功，重定向到登录页（避免刷新重复提交）；中文参数需 URL 编码
            String msg = URLEncoder.encode("注册成功，请登录", "UTF-8");
            response.sendRedirect(request.getContextPath() + "/login?msg=" + msg);
        } else {
            forwardWithMsg(request, response, result.getMsg());
        }
    }

    private void forwardWithMsg(HttpServletRequest request, HttpServletResponse response, String msg)
            throws ServletException, IOException {
        request.setAttribute("msg", msg);
        request.getRequestDispatcher("/register.jsp").forward(request, response);
    }
}
