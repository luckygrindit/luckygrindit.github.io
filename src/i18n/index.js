import zh from './zh.json';
import en from './en.json';
import ms from './ms.json';

export const dictionaries = { zh, en, ms };
/** Order of the language switcher: English, Bahasa Melayu, Chinese. */
export const tlLangs = ['en', 'ms', 'zh'];

/** BCP 47 tags used in <html lang> and hreflang. */
export const langTags = { zh: 'zh-CN', en: 'en', ms: 'ms' };

/** URL of the TolongLah page in each language. English is the default at /tolonglah/. */
export const tlPath = (lang) => (lang === 'en' ? '/tolonglah/' : `/tolonglah/${lang}/`);

/** Legacy legal pages accept ?lang= and #lang to open in the right language. */
export const legalPath = (page, lang) => `/tolonglah/${page}/?lang=${lang}#${lang}`;

export const playUrls = {
  neonsnake: 'https://play.google.com/store/apps/details?id=com.yourgame.snake',
  savetoday: 'https://play.google.com/store/apps/details?id=com.luckygrindit.savetoday',
  tolonglah: 'https://play.google.com/store/apps/details?id=com.tolonglah.app',
};

export const contactEmail = 'luckygrindit.support@gmail.com';
