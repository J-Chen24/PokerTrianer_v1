import './globals.css';
import { Inter, JetBrains_Mono } from 'next/font/google';

import { AppHeader } from '@/components/layout/AppHeader';
import { BottomTabBar } from '@/components/layout/BottomTabBar';

import type { Metadata, Viewport } from 'next';

const inter = Inter({ subsets: ['latin'], variable: '--font-inter' });
const mono = JetBrains_Mono({ subsets: ['latin'], variable: '--font-mono' });

export const metadata: Metadata = {
  title: "PokerTrainer — Texas Hold'em Trainer",
  description:
    "Local Texas Hold'em decision trainer with ranked live play. Heuristic analysis, honest labels, no solver claims.",
  applicationName: 'PokerTrainer',
  manifest: '/manifest.webmanifest',
  icons: {
    icon: '/icon-192.svg',
    apple: '/icon-192.svg',
  },
};

export const viewport: Viewport = {
  width: 'device-width',
  initialScale: 1,
  maximumScale: 1,
  themeColor: [
    { media: '(prefers-color-scheme: light)', color: '#fafafa' },
    { media: '(prefers-color-scheme: dark)', color: '#0a0a0a' },
  ],
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en" className={`${inter.variable} ${mono.variable}`}>
      <body>
        <div className="mx-auto flex min-h-screen max-w-xl flex-col">
          <AppHeader />
          <main className="flex-1 px-4 pb-32 pt-5">{children}</main>
          <BottomTabBar />
        </div>
      </body>
    </html>
  );
}
