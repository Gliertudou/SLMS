package com.gzlg.slms.util;

import com.gzlg.slms.common.FieldDiff;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 触发器日志行数据（JSON）的解析与字段级对比工具。
 * db_change_log 的 old_data / new_data 均由触发器以 JSON_OBJECT 生成，
 * 结构固定为“一层对象、值多为标量”，这里按单层对象解析即可，不引入第三方库。
 */
public final class JsonRowDiff {

    private JsonRowDiff() {
    }

    /**
     * 把一行的 JSON 文本解析成 字段名 → 字符串值（JSON null 记为 null）。
     */
    public static Map<String, String> parseFlat(String json) {
        Map<String, String> map = new LinkedHashMap<String, String>();
        if (json == null) {
            return map;
        }
        String s = json.trim();
        if (s.startsWith("{")) {
            s = s.substring(1);
        }
        if (s.endsWith("}")) {
            s = s.substring(0, s.length() - 1);
        }
        int i = 0;
        int n = s.length();
        while (i < n) {
            while (i < n && (Character.isWhitespace(s.charAt(i)) || s.charAt(i) == ',')) {
                i++;
            }
            if (i >= n) {
                break;
            }
            if (s.charAt(i) != '"') {
                break; // 非预期结构，放弃剩余部分
            }
            int[] pos = new int[]{i + 1};
            String key = readString(s, pos);
            i = pos[0];
            while (i < n && (Character.isWhitespace(s.charAt(i)) || s.charAt(i) == ':')) {
                i++;
            }
            String val;
            if (i < n && s.charAt(i) == '"') {
                pos[0] = i + 1;
                val = readString(s, pos);
                i = pos[0];
            } else if (s.startsWith("null", i)) {
                val = null;
                i += 4;
            } else if (s.startsWith("true", i)) {
                val = "true";
                i += 4;
            } else if (s.startsWith("false", i)) {
                val = "false";
                i += 5;
            } else {
                int start = i;
                while (i < n && s.charAt(i) != ',' && s.charAt(i) != '}') {
                    i++;
                }
                val = s.substring(start, i).trim();
            }
            map.put(key, val);
        }
        return map;
    }

    /**
     * 比较修改前后两行，返回按字段顺序排列的差异列表。
     */
    public static List<FieldDiff> diff(String oldJson, String newJson) {
        Map<String, String> oldMap = parseFlat(oldJson);
        Map<String, String> newMap = parseFlat(newJson);

        List<String> keys = new ArrayList<String>(oldMap.keySet());
        for (String k : newMap.keySet()) {
            if (!keys.contains(k)) {
                keys.add(k);
            }
        }

        List<FieldDiff> changed = new ArrayList<FieldDiff>();
        List<FieldDiff> same = new ArrayList<FieldDiff>();
        List<FieldDiff> list = new ArrayList<FieldDiff>();
        for (String k : keys) {
            String ov = oldMap.get(k);
            String nv = newMap.get(k);
            String status;
            if (ov == null && nv == null) {
                status = "未变";
            } else if (ov == null) {
                status = "新增";
            } else if (nv == null) {
                status = "删除";
            } else if (ov.equals(nv)) {
                status = "未变";
            } else {
                status = "修改";
            }
            FieldDiff diff = new FieldDiff(k, ov, nv, status);
            // 发生变化的字段排在最前，方便一眼看到改了什么
            if ("未变".equals(status)) {
                same.add(diff);
            } else {
                changed.add(diff);
            }
        }
        list.addAll(changed);
        list.addAll(same);
        return list;
    }

    /** 读取一个 JSON 字符串（pos 指向起始引号后一位），返回反转义后的文本 */
    private static String readString(String s, int[] pos) {
        StringBuilder sb = new StringBuilder();
        int i = pos[0];
        int n = s.length();
        while (i < n) {
            char c = s.charAt(i);
            if (c == '\\' && i + 1 < n) {
                char e = s.charAt(i + 1);
                switch (e) {
                    case '"':  sb.append('"');  i += 2; break;
                    case '\\': sb.append('\\'); i += 2; break;
                    case '/':  sb.append('/');  i += 2; break;
                    case 'b':  sb.append('\b'); i += 2; break;
                    case 'f':  sb.append('\f'); i += 2; break;
                    case 'n':  sb.append('\n'); i += 2; break;
                    case 'r':  sb.append('\r'); i += 2; break;
                    case 't':  sb.append('\t'); i += 2; break;
                    case 'u':
                        if (i + 5 < n) {
                            try {
                                sb.append((char) Integer.parseInt(s.substring(i + 2, i + 6), 16));
                                i += 6;
                            } catch (NumberFormatException ex) {
                                sb.append(e);
                                i += 2;
                            }
                        } else {
                            i += 2;
                        }
                        break;
                    default:
                        sb.append(e);
                        i += 2;
                }
            } else if (c == '"') {
                i++;
                break;
            } else {
                sb.append(c);
                i++;
            }
        }
        pos[0] = i;
        return sb.toString();
    }
}
