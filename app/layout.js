import { Inter } from "next/font/google";
import "./globals.css";

const inter = Inter({ subsets: ["latin"] });

export const metadata = {
  title: "RecipiX - AI & AR Cooking Assistant",
  description: "Cook smarter with AI-generated recipes and AR guidance.",
  viewport: "width=device-width, initial-scale=1, maximum-scale=1, user-scalable=0",
};

export default function RootLayout({ children }) {
  return (
    <html lang="en">
      <body className={inter.className} suppressHydrationWarning={true}>
        <main className="app-wrapper">
          {children}
        </main>
      </body>
    </html>
  );
}
