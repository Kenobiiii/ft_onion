<a id="es"></a>
**ES** | [EN](#en)

# ft_onion

Una página web publicada dentro de la red Tor, a la que solo se llega con una dirección `.onion`. El servidor también acepta conexiones SSH por esa misma dirección. Todo funciona en un contenedor de Docker que no publica ningún puerto. Es un proyecto de la piscina de ciberseguridad de 42.

Nota: 100/100

## Tecnologías

- Red: Tor, con un servicio onion
- Servidor web: NGINX
- Acceso remoto: OpenSSH
- Contenedor: Docker, sobre Debian Bookworm
- Página: HTML y CSS

![Página de ft_onion](images/web.png)

[Cómo funciona](#es-how) · [Inicio rápido](#es-start) · [Conceptos nuevos](#es-concepts) · [Seguridad](#es-security)

<a id="es-how"></a>
## Cómo funciona

```mermaid
flowchart LR
    V[Tor Browser] --> R((Red Tor))
    R --> T
    subgraph c [Contenedor]
        T[Tor] --> N[NGINX, puerto 80]
        T --> S[SSH, puerto 4242]
    end
```

El contenedor ejecuta tres programas. NGINX sirve la página en el puerto 80, SSH escucha en el 4242 y Tor recibe lo que llega a la dirección `.onion` y se lo pasa a uno de los dos.

No hace falta abrir puertos en el router ni en Docker, porque es Tor quien sale a conectarse a la red. Las visitas llegan por esa conexión, que ya está abierta.

La primera vez que arranca, Tor crea la clave del servicio y su dirección, y las guarda en `/var/lib/tor/hidden_service/`. Mientras exista el contenedor, la dirección es la misma.

<a id="es-start"></a>
## Inicio rápido

Hacen falta Docker y [Tor Browser](https://www.torproject.org/download/).

```bash
git clone https://github.com/Kenobiiii/ft_onion.git && cd ft_onion
```

Construir la imagen:

```bash
docker build -t ft_onion .
```

Arrancar el contenedor:

```bash
docker run -d --name onion ft_onion
```

Ver la dirección, que tarda unos segundos en estar lista:

```bash
docker exec onion cat /var/lib/tor/hidden_service/hostname
```

Esa dirección se abre en Tor Browser, con `http://` delante. Para entrar por SSH hace falta `torsocks` y tener Tor Browser abierto, que es quien da acceso a la red por el puerto 9150. La contraseña es `onion`:

```bash
torsocks -P 9150 ssh -p 4242 onion@DIRECCION.onion
```

Comprobar que no hay puertos publicados. No debe mostrar nada:

```bash
docker port onion
```

Parar y volver a arrancar con la misma dirección:

```bash
docker stop onion
```

```bash
docker start onion
```

Borrar el contenedor y la imagen. La dirección se pierde, y la próxima vez será otra:

```bash
docker rm -f onion && docker rmi ft_onion
```

<a id="es-concepts"></a>
### Conceptos nuevos

**Red Tor.** Es una red de servidores voluntarios que reenvían el tráfico cifrado por capas. Cada servidor solo sabe de quién recibe los datos y a quién se los pasa, así que ninguno conoce a la vez el origen y el destino.

**Servicio onion.** Es un servidor que solo existe dentro de Tor. Su dirección se obtiene de su clave pública, así que no necesita dominio ni DNS. En `torrc` se indica dónde guardar la clave y a qué programa enviar cada puerto:

```
HiddenServiceDir /var/lib/tor/hidden_service/
HiddenServicePort 80 127.0.0.1:80
HiddenServicePort 4242 127.0.0.1:4242
```

**Punto de encuentro.** El visitante y el servicio no se conectan directamente. Cada uno construye su propio camino por la red hasta un mismo servidor de Tor, que une los dos. Ninguno llega a ver la IP del otro, y el tráfico no sale de la red.

**Escuchar solo en local.** NGINX atiende en `127.0.0.1`, la dirección interna del propio contenedor. Solo puede hablar con él un programa que esté dentro, y ese programa es Tor:

```nginx
listen 127.0.0.1:80;
```

**Proxy SOCKS.** El cliente de SSH no sabe qué es una dirección `.onion`. Un proxy SOCKS hace la conexión en su lugar, y `torsocks` obliga a un programa a usar el de Tor.

<a id="es-security"></a>
## Seguridad

La configuración es la mínima que pide el proyecto y no está pensada para un servidor real. El acceso por SSH usa la contraseña `onion`, que es pública. Para usarlo de verdad habría que entrar con clave, desactivar las contraseñas y el acceso de root, y hacer que SSH escuche solo en `127.0.0.1`.

## Estructura

```
Dockerfile       instala los tres programas y los arranca
torrc            servicio onion y sus puertos
nginx.conf       servidor web
sshd_config      acceso por SSH
index.html       la página
```

<a id="en"></a>
[ES](#es) | **EN**

# ft_onion

A web page published inside the Tor network, which can only be reached with a `.onion` address. The server also accepts SSH connections through that same address. Everything runs in a Docker container that publishes no ports. It is a 42 cybersecurity piscine project.

Grade: 100/100

## Technologies

- Network: Tor, with an onion service
- Web server: NGINX
- Remote access: OpenSSH
- Container: Docker, based on Debian Bookworm
- Page: HTML and CSS

![ft_onion page](images/web.png)

[How it works](#en-how) · [Quick start](#en-start) · [New concepts](#en-concepts) · [Security](#en-security)

<a id="en-how"></a>
## How it works

```mermaid
flowchart LR
    V[Tor Browser] --> R((Tor network))
    R --> T
    subgraph c [Container]
        T[Tor] --> N[NGINX, port 80]
        T --> S[SSH, port 4242]
    end
```

The container runs three programs. NGINX serves the page on port 80, SSH listens on 4242, and Tor receives whatever reaches the `.onion` address and passes it to one of the two.

There is no need to open ports on the router or in Docker, because Tor is the one that connects out to the network. Visits arrive through that connection, which is already open.

The first time it starts, Tor creates the key of the service and its address, and stores them in `/var/lib/tor/hidden_service/`. As long as the container exists, the address stays the same.

<a id="en-start"></a>
## Quick start

You need Docker and [Tor Browser](https://www.torproject.org/download/).

```bash
git clone https://github.com/Kenobiiii/ft_onion.git && cd ft_onion
```

Build the image:

```bash
docker build -t ft_onion .
```

Start the container:

```bash
docker run -d --name onion ft_onion
```

See the address, which takes a few seconds to be ready:

```bash
docker exec onion cat /var/lib/tor/hidden_service/hostname
```

Open that address in Tor Browser, with `http://` in front. To connect over SSH you need `torsocks` and Tor Browser open, since it provides access to the network on port 9150. The password is `onion`:

```bash
torsocks -P 9150 ssh -p 4242 onion@ADDRESS.onion
```

Check that no ports are published. It should print nothing:

```bash
docker port onion
```

Stop and start again with the same address:

```bash
docker stop onion
```

```bash
docker start onion
```

Delete the container and the image. The address is lost, and the next one will be different:

```bash
docker rm -f onion && docker rmi ft_onion
```

<a id="en-concepts"></a>
### New concepts

**Tor network.** A network of volunteer servers that forward traffic encrypted in layers. Each server only knows who it gets the data from and who it passes it to, so none of them knows both the origin and the destination.

**Onion service.** A server that only exists inside Tor. Its address comes from its public key, so it needs no domain or DNS. The `torrc` file says where to store the key and which program each port goes to:

```
HiddenServiceDir /var/lib/tor/hidden_service/
HiddenServicePort 80 127.0.0.1:80
HiddenServicePort 4242 127.0.0.1:4242
```

**Rendezvous point.** The visitor and the service do not connect directly. Each one builds its own path through the network to the same Tor server, which joins the two. Neither gets to see the other's IP, and the traffic never leaves the network.

**Listening only locally.** NGINX listens on `127.0.0.1`, the internal address of the container itself. Only a program running inside can talk to it, and that program is Tor:

```nginx
listen 127.0.0.1:80;
```

**SOCKS proxy.** The SSH client does not know what a `.onion` address is. A SOCKS proxy makes the connection on its behalf, and `torsocks` forces a program to use the one from Tor.

<a id="en-security"></a>
## Security

The configuration is the minimum the project asks for and is not meant for a real server. SSH access uses the password `onion`, which is public. For real use, it should require a key, disable passwords and root access, and make SSH listen only on `127.0.0.1`.

## Structure

```
Dockerfile       installs the three programs and starts them
torrc            onion service and its ports
nginx.conf       web server
sshd_config      SSH access
index.html       the page
```
