def bindings(container):
    return container['HostConfig']['PortBindings'].get('80/tcp') or []

# Host port 8080 on every address goes to port 80 of web-138-0301.
if wants('web-published'):
    container = running('web-138-0301')
    assert container['Config']['Image'] == 'nginx:1.30.8-alpine', 'web-138-0301 does not run nginx:1.30.8-alpine'
    ports = bindings(container)
    assert any(b['HostPort'] == '8080' and b['HostIp'] in ('', '0.0.0.0') for b in ports), 'Container port 80 of web-138-0301 is not published on host port 8080 on all addresses'
    assert 'Welcome to nginx' in http_get('http://127.0.0.1:8080/'), 'Port 8080 does not answer with the nginx page'

# Host port 9090 on 127.0.0.1 only goes to port 80 of admin-138-0301.
if wants('admin-local'):
    container = running('admin-138-0301')
    assert container['Config']['Image'] == 'nginx:1.30.8-alpine', 'admin-138-0301 does not run nginx:1.30.8-alpine'
    ports = bindings(container)
    assert ports and all(b['HostIp'] == '127.0.0.1' and b['HostPort'] == '9090' for b in ports), 'Container port 80 of admin-138-0301 is not published on 127.0.0.1:9090 only'
    assert 'Welcome to nginx' in http_get('http://127.0.0.1:9090/'), 'Port 9090 does not answer with the nginx page'

# The learner found the random host port of app-138-0301.
if wants('app-port'):
    saved = read_file(STUDENT / 'app-port-138-0301.txt')
    container = running('app-138-0301')
    assert container['Id'] == read_file('/var/lib/astrona-lab/app.id'), 'app-138-0301 is not the container the lab started with'
    port = container['NetworkSettings']['Ports']['80/tcp'][0]['HostPort']
    assert saved == port, f'app-port-138-0301.txt holds {saved!r}, not the host port of app-138-0301'
