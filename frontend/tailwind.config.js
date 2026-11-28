/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "./index.html",
    "./src/**/*.{js,ts,jsx,tsx}",
  ],
  theme: {
    extend: {
      colors: {
        // Inzovate Technologies Electric Azure & Cobalt Brand Spectrum
        indigo: {
          50: '#f0f9ff',
          100: '#e0f2fe',
          200: '#bae6fd',
          300: '#7dd3fc',
          400: '#38bdf8', // Electric Cyan (Logo Highlight)
          500: '#0ea5e9', // Sky Blue
          600: '#0284c7', // Primary Inzovate Azure (Logo Front Facet)
          700: '#0369a1', // Cobalt Blue (Logo Right Facet)
          800: '#075985', // Shadow Blue
          900: '#0c4a6e', // Deep Navy Slate
          950: '#082f49',
        },
        primary: {
          50: '#f0f9ff',
          100: '#e0f2fe',
          200: '#bae6fd',
          300: '#7dd3fc',
          400: '#38bdf8',
          500: '#0ea5e9',
          600: '#0284c7',
          700: '#0369a1',
          800: '#075985',
          900: '#0c4a6e',
        },
        brand: {
          cyan: '#38bdf8',
          azure: '#0284c7',
          cobalt: '#0369a1',
          midnight: '#082f49',
        }
      }
    },
  },
  plugins: [],
}
