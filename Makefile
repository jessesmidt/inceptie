include srcs/.env

NAME    = inception
COMPOSE = srcs/docker-compose.yml
DC      = docker compose -p $(NAME) -f $(COMPOSE)

all:
	sudo mkdir -p $(DATA_PATH)/database $(DATA_PATH)/wordpress_files
	$(DC) up -d --build

down:
	$(DC) down

clean:
	$(DC) down -v --rmi all

fclean: clean
	sudo rm -rf $(DATA_PATH)/database $(DATA_PATH)/wordpress_files

re: fclean all

.PHONY: all down clean fclean re

help:
	@echo "Inception - Available Make targets:"
	@echo ""
	@echo "		make all			- Build and start containers"
	@echo "		make down			- Stop containers, keep data"
	@echo "		make clean			- Stop and remove containers and data"
	@echo "		make fclean			- clean plus deleting directories"
	@echo "		make re				- fclean then all"
	@echo "		"
	@echo ""