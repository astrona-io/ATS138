# The token from the first log line, saved by the learner.
if wants('token-saved'):
    saved = read_file(STUDENT / 'token-138-0201.txt')
    token = read_file('/var/lib/astrona-lab/token')
    assert saved == token, f'token-138-0201.txt holds {saved!r}, not the startup token from the logs'

# A file made with docker exec inside the original, still running api container.
if wants('ready-file'):
    container = running('api-138-0201')
    assert container['Id'] == read_file('/var/lib/astrona-lab/api.id'), 'api-138-0201 is not the container the lab started with'
    ready = docker('exec', 'api-138-0201', 'cat', '/data/ready', success=False)
    assert ready.returncode == 0, 'The file /data/ready does not exist inside api-138-0201'
    assert ready.stdout.strip() == 'ok', f'/data/ready holds {ready.stdout.strip()!r}, not ok'

# The IP address of db-138-0201 on its network.
if wants('db-ip'):
    saved = read_file(STUDENT / 'db-ip-138-0201.txt')
    container = running('db-138-0201')
    addresses = [net['IPAddress'] for net in container['NetworkSettings']['Networks'].values() if net.get('IPAddress')]
    assert addresses, 'db-138-0201 has no IP address'
    assert saved in addresses, f'db-ip-138-0201.txt holds {saved!r}, not the address of db-138-0201 ({addresses[0]})'

# The CPU-hungry worker is stopped; the idle workers still run.
if wants('busy-stopped'):
    busy = read_file('/var/lib/astrona-lab/busy')
    container = inspect('container', f'worker-{busy}-138-0201')
    assert container['State']['Status'] == 'exited', 'The busiest worker container still runs'
    for worker in 'abc':
        if worker != busy:
            running(f'worker-{worker}-138-0201')
