package com.gzlg.slms.util;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

/**
 * 密码加密与校验工具（JDK 自带 SHA-256，无额外依赖）
 */
public class PasswordUtil {

    /**
     * 计算 SHA-256 哈希（64 位小写十六进制）
     */
    public static String sha256(String plain) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] bytes = md.digest(plain.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder();
            for (byte b : bytes) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException("SHA-256 算法不可用", e);
        }
    }

    /**
     * 校验密码规则：6—16 位，且同时包含字母和数字
     */
    public static boolean isValid(String pwd) {
        if (pwd == null) {
            return false;
        }
        if (pwd.length() < 6 || pwd.length() > 16) {
            return false;
        }
        boolean hasLetter = pwd.matches(".*[a-zA-Z].*");
        boolean hasDigit = pwd.matches(".*[0-9].*");
        return hasLetter && hasDigit;
    }
}
