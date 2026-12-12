SERVICE_NAME=hello-world-printer
DOCKER_IMG_NAME=$(SERVICE_NAME)
USERNAME=bettybu
TAG=$(USERNAME)/$(DOCKER_IMG_NAME)

.PHONY: dep test test_verbose lint run docker_build docker_run docker_stop docker_start docker_remove docker_push

.DEFAULT_GOAL := test

dep:
	pip install -r requirements.txt; \
	pip install -r test_requirements.txt

run:
	python main.py

test:
	PYTHONPATH=. py.test

test_verbose:
	PYTHONPATH=. py.test --verbose -s

lint:
	flake8 hello_world test

docker_build:
	docker build -t $(DOCKER_IMG_NAME) .

docker_run: docker_build
	docker run \
	    --name $(SERVICE_NAME)-dev \
	    -p 5000:5000 \
	    -d $(DOCKER_IMG_NAME)

docker_stop:
	docker stop $(SERVICE_NAME)-dev

docker_start:
	docker start $(SERVICE_NAME)-dev

docker_push: docker_build
	@docker login --username $(USERNAME) --password $${DOCKER_PASSWORD}; \
	docker tag $(DOCKER_IMG_NAME) $(TAG); \
	docker push $(TAG); \
	docker logout;

docker_remove:
	docker rm $(SERVICE_NAME)-dev

docker_commit:
	docker commit $(SERVICE_NAME)-dev $(USERNAME)/$(SERVICE_NAME):latest
