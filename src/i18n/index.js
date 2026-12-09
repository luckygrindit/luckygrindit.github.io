import zh from './zh.json';
import en from './en.json';
import ms from './ms.json';

export const dictionaries = { zh, en, ms };
export const tlLangs = ['zh', 'en', 'ms'];

/** BCP 47 tags used in <html lang> and hreflang. */
export const langTags = { zh: 'zh-CN', en: 'en', ms: 'ms' };

/** URL of the TolongLah page in each language. Chinese is the default at /tolonglah/. */
export const tlPath = (lang) => (lang === 'zh' ? '/tolonglah/' : `/tolonglah/${lang}/`);

/** Legacy legal pages accept ?lang= and #lang to open in the right language. */
export const legalPath = (page, lang) => `/tolonglah/${page}/?lang=${lang}#${lang}`;

export const playUrls = {
  neonsnake: 'https://play.google.com/store/apps/details?id=com.yourgame.snake',
};

export const contactEmail = 'luckygrindit.support@gmail.com';
