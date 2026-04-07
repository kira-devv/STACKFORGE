all:
	mkdir -p /home/kali/data/wordpress
	mkdir -p /home/kali/data/mariadb
	docker compose -f srcs/docker-compose.yml --env-file srcs/.env up -d --build

down:
	docker compose -f srcs/docker-compose.yml --env-file srcs/.env down

clean:
	docker compose -f srcs/docker-compose.yml --env-file srcs/.env down --rmi all -v

fclean: clean
	sudo rm -rf /home/kali/data

re: fclean all

.PHONY: all down re clean fclean