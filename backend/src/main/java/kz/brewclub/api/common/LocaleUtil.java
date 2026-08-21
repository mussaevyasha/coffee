package kz.brewclub.api.common;

import org.springframework.context.i18n.LocaleContextHolder;

import java.util.Locale;

/** Resolves localized ru/kk pairs for the current request locale (default ru). */
public final class LocaleUtil {

    private LocaleUtil() {
    }

    public static String resolve(String ru, String kk) {
        Locale locale = LocaleContextHolder.getLocale();
        if (locale != null && "kk".equalsIgnoreCase(locale.getLanguage()) && kk != null && !kk.isBlank()) {
            return kk;
        }
        return ru;
    }
}
