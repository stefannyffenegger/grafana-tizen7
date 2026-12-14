// Tizen 7 (Chromium 94) build: flatten CSS features newer than Chrome 94.
module.exports = {
  plugins: [
    require('@csstools/postcss-cascade-layers')(), // @layer needs Chrome 99
    require('@csstools/postcss-light-dark-function')(), // light-dark() needs Chrome 123
    require('autoprefixer')(),
    require('postcss-reporter')(),
  ],
};
