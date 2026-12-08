package com.gzlg.slms.controller;

import com.gzlg.slms.util.CaptchaUtil;

import javax.imageio.ImageIO;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.awt.image.BufferedImage;
import java.io.IOException;

/**
 * 图形验证码接口
 * GET /captcha → 返回 PNG 验证码图片，验证码文本写入 Session（key = "captcha"）
 */
@WebServlet("/captcha")
public class CaptchaServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 禁止缓存，避免浏览器复用旧图片
        response.setContentType("image/png");
        response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);

        String text = CaptchaUtil.randomText(4);
        request.getSession().setAttribute("captcha", text);

        BufferedImage image = CaptchaUtil.render(text);
        ImageIO.write(image, "png", response.getOutputStream());
    }
}
