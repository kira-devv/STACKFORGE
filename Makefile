DC            = cd srcs && docker compose
VOLUME_PATH   = /home/$(USER)/data
WP_VOL        = $(VOLUME_PATH)/wordpress
DB_VOL        = $(VOLUME_PATH)/mariadb
DOMAIN        = $(USER).42.fr
 
all: setup build up
 
setup:
	@mkdir -p $(WP_VOL) $(DB_VOL)
	@grep -q "$(DOMAIN)" /etc/hosts || echo "127.0.0.1 $(DOMAIN)" | sudo tee -a /etc/hosts
 
build:
	@$(DC) build --no-cache
 
up:
	@$(DC) up -d
 
down:
	@$(DC) down
 
clean: down
	@docker system prune -af
	@docker volume ls -q | xargs -r docker volume rm
 
fclean: clean
	@sudo rm -rf $(VOLUME_PATH)
	@sudo sed -i '/$(DOMAIN)/d' /etc/hosts
 
logs:
	@$(DC) logs -f
 
status:
	@$(DC) ps
 
re: fclean all
 
.PHONY: all setup build up down clean fclean logs status re
 