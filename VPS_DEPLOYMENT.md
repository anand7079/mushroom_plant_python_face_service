# Python service on a Hostinger VPS

The Python face service remains in this repository. For the full attendance deployment, clone this repository beside the attendance application and start the attendance application’s Docker Compose stack. That stack builds this Dockerfile directly.

## Full application deployment

Place the repositories beside each other as follows.

~~~
attendance/
mushroom_plant_python_face_service/
~~~

In the attendance repository, set PYTHON_SERVICE_PATH in its .env if the Python directory has another location. Set FACE_SERVICE_API_KEY in the attendance .env. Run docker compose up -d --build from the attendance directory. Compose supplies the matching Python service key and connects Java to http://python:8000.

## Run Python independently

For a standalone instance, copy the example and set SERVICE_API_KEY to the value used by the calling application.

~~~bash
cp .env.vps.example .env
nano .env
docker compose -f compose.vps.yml up -d --build
docker compose -f compose.vps.yml ps
curl http://127.0.0.1:8000/health
~~~

The standalone port is available on the VPS loopback address. Do not run this standalone stack alongside the full attendance stack unless you intend to run a second instance. Use the full stack for the built-in Java connection.

## Updates and logs

~~~bash
docker compose -f compose.vps.yml logs --tail=100 python
~~~

For the full stack, pull changes in both repositories and rebuild from the attendance directory. For standalone deployment, pull changes here and rerun the compose up command. The image downloads the SFace model during the build, so the VPS needs internet access.