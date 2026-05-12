/** @type {import('tailwindcss').Config} */
export default {
  content: ["./index.html", "./src/**/*.{ts,tsx}"],
  theme: {
    extend: {
      colors: {
        // Scan & Vind brand palette (Stitch tokens, ported from Flutter theme)
        brand: {
          primary: "#003073",
          primaryContainer: "#1C4792",
          onPrimary: "#FFFFFF",
          onPrimaryContainer: "#9BB9FF",
          secondary: "#C68B32",
          secondaryContainer: "#F3D7AA",
          onSecondary: "#FFFFFF",
          onSecondaryContainer: "#4A2D00",
          tertiary: "#28353E",
        },
        surface: {
          DEFAULT: "#F7F9FC",
          bright: "#F7F9FC",
          dim: "#D8DADD",
          lowest: "#FFFFFF",
          low: "#F2F4F7",
          mid: "#ECEEF1",
          high: "#E6E8EB",
          highest: "#E0E3E6",
        },
        ink: {
          DEFAULT: "#191C1E",
          muted: "#434751",
          outline: "#747782",
          outlineSoft: "#C3C6D3",
        },
      },
      fontFamily: {
        sans: ["Inter", "ui-sans-serif", "system-ui", "Apple Color Emoji"],
      },
      borderRadius: {
        sm: "4px",
        md: "8px",
        lg: "12px",
        xl: "16px",
        "2xl": "20px",
        full: "9999px",
      },
      boxShadow: {
        card: "0 1px 2px 0 rgba(16,24,40,0.04), 0 2px 6px 0 rgba(16,24,40,0.04)",
        sheet: "0 -8px 24px rgba(16,24,40,0.08)",
      },
      keyframes: {
        "fade-in": {
          "0%": { opacity: "0" },
          "100%": { opacity: "1" },
        },
        "slide-up": {
          "0%": { transform: "translateY(8px)", opacity: "0" },
          "100%": { transform: "translateY(0)", opacity: "1" },
        },
      },
      animation: {
        "fade-in": "fade-in 200ms ease-out",
        "slide-up": "slide-up 220ms ease-out",
      },
    },
  },
  plugins: [],
};
