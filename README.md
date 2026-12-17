# CXT Discovery: Protein Browser Application

The app is derived from the base layer template application that shows how to leverage Cesium's BaseLayer to
get a batteries-included web application. It includes:

- A Tornado-based Python web application that can be customized to your liking
- WebSockets
- A TypeScript, Redux & React frontend, bundled with rspack
- Process management via supervisord
- Proxy configuration via nginx
- Authentication (currently using Google) via Python Social Auth
- Long-running computation off the request loop, with results pushed over WebSockets

## Customization guide

Clone this repository:

`git clone --recursive https://github.com/bids-biojupyter/protein-browser.git`

Initialize the postgres database:

`make db_init`

Start the application with:

`make run`

In another window, run `make log`.

You should now be able to navigate to `http://localhost:5000`.

Run `make help` for descriptions of other Make targets.

## Protein structure viewer

The page at `/structure` (or `/structure?accession=P01116` for a given protein) is a 3Dmol.js viewer that shows the AlphaFold model for a UniProt
accession, coloured by model confidence. The code is in
`static/js/components/StructureViewer.tsx` and `static/js/alphafold.ts`.
To add another page, add a route in `template_app/app_server.py` and a case in `static/js/pages.ts`.

The browser downloads models directly from AlphaFold DB: nothing is cached, the model
version is whatever AlphaFold DB serves that day, and that service sees which proteins are viewed.

## Running with Docker

To run the app and a Postgres database in containers:

```
cp config.docker.yaml.example config.docker.yaml   # set a password in it
export DB_PASSWORD=<the same password>
docker compose up --build
```

The app is then at `http://localhost:5000`. Use letters and digits only in
the password. If port 5000 is taken (on macOS, by AirPlay Receiver), run
`export APP_PORT=5050` first and use that port instead.

## Checking the workflows

The GitHub Actions workflows are checked with [zizmor](https://docs.zizmor.sh), a security linter.
It runs as a pre-commit hook, on each commit and in CI. To run it by hand:

```
uvx zizmor .github
pre-commit run zizmor --all-files
```

## Additional documentation on baselayer

Please refer to http://cesium-ml.org/baselayer/
