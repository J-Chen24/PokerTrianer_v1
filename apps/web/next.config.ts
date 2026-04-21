import type { NextConfig } from 'next';

const nextConfig: NextConfig = {
  reactStrictMode: true,
  transpilePackages: [
    '@pokertrainer/shared',
    '@pokertrainer/poker-engine',
    '@pokertrainer/training-core',
    '@pokertrainer/simulation-core',
    '@pokertrainer/rating',
    '@pokertrainer/db',
  ],
  experimental: {
    typedRoutes: false,
  },
};

export default nextConfig;
