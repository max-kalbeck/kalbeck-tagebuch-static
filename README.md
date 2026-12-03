# Digitale Edition des Tagebuchs von Max Kalbeck (1896–1897)


* data is fetched from https://github.com/max-kalbeck/kalbeck-tagebuch-data
* build with [DSE-Static-Cookiecutter](https://github.com/acdh-oeaw/dse-static-cookiecutter)

## Enriching entity relations

Run `uv run pyscripts/enrich_index.py -r data/extern/relations.xml -d data/indices`
to enrich all five indices together. Missing entities directly related to an
originally indexed entity are retrieved from the PMB XML exports. They receive
only relations involving an original entity; their other relations are not
expanded. Added entities are marked with `ana="#relation-only"` so rerunning the
script does not expand through them. Existing relation entries are retained.
PMB aliases are resolved to a single indexed entity, and relation endpoints are
updated to its indexed ID. The five PMB XML exports are downloaded on each run
to resolve aliases, including those absent from the local indices.

The legacy `-i path/to/index.xml` option also updates the other indices in the
same directory. With `-o`, only the named index is written to the specified
output; the other indices are updated in place.

## dockerize your application

* To build the image run: `docker build -f docker/Dockerfile -t kalbeck-tagebuch-static .`
* To run the container: `docker run -p 80:80 --rm --name kalbeck-tagebuch-static kalbeck-tagebuch-static`

## Licences

This project is released under the [MIT Licence](LICENSE)

### third-party JavaScript libraries
The code for all third-party JavaScript libraries used is included in the `html/vendor` folder, their respective licences can be found either in a `LICENSE.txt` file or directly in the header of the `.js` file

### SAXON-HE
The projects also includes Saxon-HE, which is licenced separately under the Mozilla Public Licence, Version 2.0 (MPL 2.0). See the dedicated [LICENSE.txt](saxon/notices/LICENSE.txt)

### Images

Logo images contained in the `html/images/logos/` folder are subject to separate licences or terms of use. See the dedicated [LICENSE](html/images/logos/notices/LICENCE.txt).

