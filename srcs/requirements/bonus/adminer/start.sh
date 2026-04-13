#!/bin/bash

mkdir -p /run/php

service php7.4-fpm start

nginx -g "daemon off;"