<a id="es"></a>
**ES** | [EN](#en)

# ft_onion

Página web estática publicada como servicio oculto de Tor, accesible mediante una dirección `.onion`, con nginx para servir la web y sshd para entrar por SSH en el puerto 4242. Todo corre en un único contenedor Docker. Proyecto de la Cybersecurity Piscine de 42.

## Tecnologías

- Docker, sobre la imagen `debian:bookworm-slim`
- nginx
- Tor
- OpenSSH (`openssh-server`)
- HTML

## Explicación

El contenedor ejecuta tres procesos: nginx sirve el `index.html` en el puerto 80, sshd escucha en el 4242 y Tor publica ambos como servicio oculto. El `torrc` le dice a Tor que reenvíe lo que llegue a la dirección `.onion` hacia los puertos locales de nginx y sshd. Tor genera la clave y la dirección la primera vez que arranca y las guarda en `/var/lib/tor/hidden_service/`.

No se publica ningún puerto del contenedor al host (no hay `-p` ni `EXPOSE`), y nginx escucha solo en `127.0.0.1`. La única entrada desde fuera es la dirección `.onion`, tal como pide el subject.

El `CMD` arranca sshd y nginx en segundo plano y deja Tor en primer plano para que el contenedor siga vivo mientras Tor corre.

Es una configuración mínima a propósito: el SSH usa contraseña (usuario `onion`, contraseña `onion`) y permite root, sin fortificación, porque no se ha hecho la parte bonus.

### Conceptos nuevos

**Servicio oculto (onion service)**: un servidor al que solo se llega por Tor y cuya IP real no se revela. La dirección `.onion` se deriva de su clave pública, así que no hace falta DNS ni registrar nada. En el proyecto se declara con dos líneas del `torrc`:

```
HiddenServiceDir /var/lib/tor/hidden_service/
HiddenServicePort 80 127.0.0.1:80
```

**Circuito de tres nodos y punto de encuentro**: el cliente construye un circuito de tres relés y el servicio hace lo mismo por su lado, y ambos se encuentran en un punto de rendezvous. El nodo de entrada conoce al cliente pero no el destino, el de salida conoce el destino pero no al cliente, y el del medio no conoce ninguno de los dos. Ningún nodo tiene la información completa. Tor elige los relés por su cuenta, así que el `torrc` no los configura.

**SSH a través de Tor**: el cliente SSH no sabe resolver `.onion`, así que se le indica un proxy SOCKS de Tor para que haga la conexión, por ejemplo con `ProxyCommand`.

**Aislamiento en red con Docker**: sin publicar puertos, el contenedor no es alcanzable desde el host. Con nginx ligado a `127.0.0.1` dentro del contenedor, solo Tor, que corre en el mismo contenedor, puede hablar con él.

## Estructura

```
ft_onion/
├── Dockerfile      imagen: instala nginx, tor y openssh, copia la configuración y arranca los servicios
├── index.html      página estática que se muestra
├── nginx.conf      servidor en 127.0.0.1:80
├── sshd_config     SSH en el puerto 4242
└── torrc           servicio oculto: puertos 80 y 4242
```

## Uso

Construir la imagen y levantar el contenedor:

```bash
docker build -t ft_onion .
docker run -d --name onion ft_onion
```

Obtener la dirección `.onion` (Tor tarda unos segundos en arrancar):

```bash
docker exec onion cat /var/lib/tor/hidden_service/hostname
```

La web se abre con Tor Browser (o la ventana privada con Tor de Brave) en `http://<hostname>.onion`. Para entrar por SSH, con un proxy SOCKS de Tor escuchando en el puerto 9150 y la contraseña `onion`:

```bash
ssh -p 4242 -o ProxyCommand="nc -X 5 -x 127.0.0.1:9150 %h %p" onion@<hostname>.onion
```

Ver los logs de Tor y comprobar que no hay puertos publicados:

```bash
docker logs onion
docker port onion
```

Parar y volver a arrancar, conservando la misma dirección `.onion`:

```bash
docker stop onion
docker start onion
```

Tumbar el proyecto por completo:

```bash
docker rm -f onion
docker rmi ft_onion
```

Al borrar el contenedor con `docker rm` se pierde la clave del servicio y la próxima vez se genera una dirección `.onion` distinta.

<a id="en"></a>
[ES](#es) | **EN**

# ft_onion

Static web page published as a Tor hidden service, reachable through a `.onion` address, with nginx serving the page and sshd providing SSH access on port 4242. Everything runs in a single Docker container. Project from the 42 Cybersecurity Piscine.

## Technologies

- Docker, on the `debian:bookworm-slim` image
- nginx
- Tor
- OpenSSH (`openssh-server`)
- HTML

## Explanation

The container runs three processes: nginx serves `index.html` on port 80, sshd listens on 4242, and Tor publishes both as a hidden service. The `torrc` tells Tor to forward whatever arrives at the `.onion` address to the local nginx and sshd ports. Tor generates the key and the address the first time it starts and stores them in `/var/lib/tor/hidden_service/`.

No container port is published to the host (no `-p`, no `EXPOSE`), and nginx only listens on `127.0.0.1`. The only way in from outside is the `.onion` address, as the subject requires.

The `CMD` starts sshd and nginx in the background and keeps Tor in the foreground so the container stays alive while Tor runs.

The setup is minimal on purpose: SSH uses a password (user `onion`, password `onion`) and allows root, with no hardening, because the bonus part was not done.

### New concepts

**Hidden service (onion service)**: a server that can only be reached through Tor and whose real IP is never revealed. The `.onion` address is derived from its public key, so no DNS or registration is needed. In this project it is declared with two lines in the `torrc`:

```
HiddenServiceDir /var/lib/tor/hidden_service/
HiddenServicePort 80 127.0.0.1:80
```

**Three-hop circuit and rendezvous point**: the client builds a circuit of three relays, the service does the same on its side, and both meet at a rendezvous point. The entry node knows the client but not the destination, the exit node knows the destination but not the client, and the middle node knows neither. No single node has the full picture. Tor picks the relays itself, so the `torrc` does not configure them.

**SSH over Tor**: the SSH client cannot resolve `.onion` names, so it is pointed at a Tor SOCKS proxy to make the connection, for example with `ProxyCommand`.

**Network isolation with Docker**: with no published ports the container is not reachable from the host. With nginx bound to `127.0.0.1` inside the container, only Tor, running in the same container, can talk to it.

## Structure

```
ft_onion/
├── Dockerfile      image: installs nginx, tor and openssh, copies the config and starts the services
├── index.html      static page that is served
├── nginx.conf      server on 127.0.0.1:80
├── sshd_config     SSH on port 4242
└── torrc           hidden service: ports 80 and 4242
```

## Usage

Build the image and start the container:

```bash
docker build -t ft_onion .
docker run -d --name onion ft_onion
```

Get the `.onion` address (Tor takes a few seconds to start):

```bash
docker exec onion cat /var/lib/tor/hidden_service/hostname
```

Open the page with Tor Browser (or Brave's private window with Tor) at `http://<hostname>.onion`. For SSH, with a Tor SOCKS proxy listening on port 9150 and the password `onion`:

```bash
ssh -p 4242 -o ProxyCommand="nc -X 5 -x 127.0.0.1:9150 %h %p" onion@<hostname>.onion
```

Check Tor's logs and confirm no ports are published:

```bash
docker logs onion
docker port onion
```

Stop and start again, keeping the same `.onion` address:

```bash
docker stop onion
docker start onion
```

Take the project down completely:

```bash
docker rm -f onion
docker rmi ft_onion
```

Removing the container with `docker rm` loses the service key, so the next run generates a different `.onion` address.
