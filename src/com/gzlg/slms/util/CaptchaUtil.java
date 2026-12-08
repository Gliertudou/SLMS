package com.gzlg.slms.util;

import java.awt.Color;
import java.awt.Font;
import java.awt.Graphics2D;
import java.awt.RenderingHints;
import java.awt.image.BufferedImage;
import java.util.Random;

/**
 * 图形验证码工具：生成随机验证码文本，并渲染为图片（无第三方依赖）
 */
public class CaptchaUtil {

    /** 字符集：剔除易混淆的 0/1/I/O */
    private static final String CHARS = "23456789ABCDEFGHJKLMNPQRSTUVWXYZ";
    private static final int WIDTH = 120;
    private static final int HEIGHT = 42;

    private CaptchaUtil() {
    }

    /**
     * 生成指定长度的随机验证码文本
     */
    public static String randomText(int length) {
        Random r = new Random();
        StringBuilder sb = new StringBuilder(length);
        for (int i = 0; i < length; i++) {
            sb.append(CHARS.charAt(r.nextInt(CHARS.length())));
        }
        return sb.toString();
    }

    /**
     * 把验证码文本渲染为图片（深色背景 + 霓虹绿文字，匹配暗黑霓虹主题）
     */
    public static BufferedImage render(String text) {
        BufferedImage img = new BufferedImage(WIDTH, HEIGHT, BufferedImage.TYPE_INT_RGB);
        Graphics2D g = img.createGraphics();
        Random r = new Random();

        // 背景：深灰（与主题一致）
        g.setColor(new Color(28, 28, 30));
        g.fillRect(0, 0, WIDTH, HEIGHT);

        g.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);

        // 干扰线
        for (int i = 0; i < 6; i++) {
            int gray = 60 + r.nextInt(90);
            g.setColor(new Color(gray, gray, gray));
            g.drawLine(r.nextInt(WIDTH), r.nextInt(HEIGHT), r.nextInt(WIDTH), r.nextInt(HEIGHT));
        }

        // 文字（每字符独立绘制，颜色与纵向位置微随机）
        Font font = new Font("SansSerif", Font.BOLD, 26);
        g.setFont(font);
        int step = WIDTH / (text.length() + 1);
        for (int i = 0; i < text.length(); i++) {
            // 霓虹绿为主，叠加轻微亮度抖动
            int gv = 200 + r.nextInt(55);
            g.setColor(new Color(157, gv, 0));
            int x = step * (i + 1) - 14;
            int y = 28 + r.nextInt(7) - 3;
            g.drawString(String.valueOf(text.charAt(i)), x, y);
        }

        // 噪点
        for (int i = 0; i < 50; i++) {
            int gray = 80 + r.nextInt(120);
            g.setColor(new Color(gray, gray, gray));
            g.fillRect(r.nextInt(WIDTH), r.nextInt(HEIGHT), 1, 1);
        }

        g.dispose();
        return img;
    }
}
