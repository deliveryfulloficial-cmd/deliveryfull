module.exports = {
  apps: [
    {
      name: 'Delivery-Backend',
      cwd: './',
      script: 'backend/dist/server.js',
      instances: 1,
      autorestart: true,
      watch: false,
      env: {
        NODE_ENV: 'production',
        SAAS_CHECK_ENABLED: 'true',
        SAAS_CHECK_SCHEDULE_CRON: '0 9 * * *',
        SAAS_CHECK_TIMEZONE: 'America/Sao_Paulo',
        SAAS_DIAS_SUSPENSAO: '6',
        SAAS_DIAS_INATIVACAO: '10',
        SAAS_CHECK_RUN_ON_BOOT: 'false',
      },
      env_production: {
        NODE_ENV: 'production',
        SAAS_CHECK_ENABLED: 'true',
        SAAS_CHECK_SCHEDULE_CRON: '0 9 * * *',
        SAAS_CHECK_TIMEZONE: 'America/Sao_Paulo',
        SAAS_DIAS_SUSPENSAO: '6',
        SAAS_DIAS_INATIVACAO: '10',
        SAAS_CHECK_RUN_ON_BOOT: 'false',
      },
    },
    {
      name: 'Delivery-Frontend',
      cwd: './',
      // Executa "serve" de forma multiplataforma
      // Windows usa cmd, Linux/Mac executa o bin local
      script: process.platform === 'win32' ? 'cmd' : 'node_modules/.bin/serve',
      args: process.platform === 'win32'
        ? '/c node_modules\\.bin\\serve.cmd -s dist -l 4173'
        : ['-s', 'dist', '-l', '4173'],
      instances: 1,
      exec_mode: 'fork',
      interpreter: 'none',
      autorestart: true,
      watch: false,
      env: {
        NODE_ENV: 'production',
      },
      env_production: {
        NODE_ENV: 'production',
      },
    },
  ],
};