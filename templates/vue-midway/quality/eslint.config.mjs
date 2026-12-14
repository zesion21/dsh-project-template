import axiosRule from './axios-rule.mjs'
import tsParser from '@typescript-eslint/parser'
import tsPlugin from '@typescript-eslint/eslint-plugin'
import vueParser from 'vue-eslint-parser'
import vuePlugin from 'eslint-plugin-vue'

const common = {
  'max-lines-per-function': ['error', 80],
  'no-var': 'error',
  eqeqeq: ['error', 'always'],
  '@typescript-eslint/no-explicit-any': 'error',
}

export default [
  {
    files: ['frontend/src/**/*.{ts,tsx,vue}'],
    plugins: { project: { rules: { 'axios-default': axiosRule } } },
    rules: { 'project/axios-default': 'error' },
  },
  { ignores: ['**/dist/**', '**/build/**', '**/coverage/**'] },
  {
    files: ['**/*.{ts,tsx,cts,mts,vue}'],
    plugins: { '@typescript-eslint': tsPlugin },
    languageOptions: { parser: tsParser },
    rules: common,
  },
  {
    files: ['**/*.vue'],
    plugins: { vue: vuePlugin },
    languageOptions: { parser: vueParser, parserOptions: { parser: tsParser } },
    rules: {
      'vue/block-lang': ['error', { script: { lang: 'ts' }, style: { lang: 'less' } }],
      'vue/component-api-style': ['error', ['script-setup']],
      'vue/enforce-style-attribute': ['error', { allow: ['scoped', 'module'] }],
    },
  },
]
