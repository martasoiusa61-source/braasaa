FROM php:8.2-apache-bookworm

# Instalar dependências e extensões do PostgreSQL
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        libpq-dev \
        unzip \
        git \
    && docker-php-ext-install pdo_pgsql pgsql \
    && a2enmod rewrite \
    && rm -rf /var/lib/apt/lists/*

# Instalar Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Diretório da aplicação
WORKDIR /var/www/html

# Configuração do Apache
COPY 000-default.conf /etc/apache2/sites-available/000-default.conf

# Instalar dependências do PHP
COPY composer.json composer.lock ./
RUN composer install --no-dev --optimize-autoloader --no-scripts

# Copiar aplicação
COPY . .

# Otimizar autoload
RUN composer dump-autoload --optimize --no-dev

# Permissões: Define o dono e garante que as pastas sejam legíveis (755)
RUN chown -R www-data:www-data /var/www/html && \
    chmod -R 755 /var/www/html

# Porta do Apache
EXPOSE 80

CMD ["apache2-foreground"]
