
all:
	mkdir -p /home/${USER}/data/wordpress
	mkdir -p /home/${USER}/data/mariadb
	docker compose -f srcs/docker-compose.yml --env-file srcs/.env up -d --build

clean:
	docker compose -f srcs/docker-compose.yml --env-file srcs/.env down --rmi all -v

status:
	@echo "--- Containers ---"
	docker compose -f srcs/docker-compose.yml ps
	@echo "\n--- Images ---"
	docker images
	@echo "\n--- Volumes ---"
	docker volume ls
	@echo "\n--- Networks ---"
	docker network ls
logs:
	docker compose -f srcs/docker-compose.yml logs -f

down:
	docker compose -f srcs/docker-compose.yml --env-file srcs/.env down
debug:
	@echo "--- Checking Container Status and logs---"
	docker compose -f srcs/docker-compose.yml ps
	@echo "\n--- Showing Logs ---"
	docker compose -f srcs/docker-compose.yml logs

fclean: clean
	sudo rm -rf /home/${USER}/data

re: fclean all

.PHONY: all down re clean fclean