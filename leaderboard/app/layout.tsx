import type { Metadata } from "next";
import "./globals.css";
export const metadata: Metadata = {
  title: "Snowball · World leaderboard",
  description: "See the best ten-frame games on Lake Superior. Compare all scores or switch between Normal and Hard.",
  icons: {icon: "/favicon.svg"},
};
export default function RootLayout({ children }: { children: React.ReactNode }) {
  return <html lang="en"><body>{children}</body></html>;
}
