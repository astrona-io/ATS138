# Variables from the env file plus one -e variable.
if wants('env-loaded'):
    container = running('envcheck-138-0401')
    assert container['Config']['Image'] == 'alpine:3.24.4', 'envcheck-138-0401 does not run alpine:3.24.4'
    env = container['Config']['Env'] or []
    for pair in ('APP_MODE=production', 'APP_COLOR=blue', 'APP_REGION=eu-north'):
        assert pair in env, f'envcheck-138-0401 does not have {pair}'

# busybox with its command replaced.
if wants('command-override'):
    container = inspect('container', 'greeter-138-0401')
    assert container['Config']['Image'] == 'busybox:1.37.0', 'greeter-138-0401 does not run busybox:1.37.0'
    assert container['Config']['Cmd'] == ['echo', 'hello-138-0401'], f'greeter-138-0401 ran {container["Config"]["Cmd"]}, not echo hello-138-0401'
    assert container['State']['Status'] == 'exited' and container['State']['ExitCode'] == 0, 'greeter-138-0401 did not finish with exit code 0'
    logs = docker('logs', 'greeter-138-0401').stdout.strip()
    assert logs == 'hello-138-0401', f'greeter-138-0401 printed {logs!r}'

# redis with its entrypoint replaced by redis-server and the command --version.
if wants('entrypoint-override'):
    container = inspect('container', 'redis-version-138-0401')
    assert container['Config']['Image'] == 'redis:8.8.4-alpine', 'redis-version-138-0401 does not run redis:8.8.4-alpine'
    assert container['Config']['Entrypoint'] == ['redis-server'], f'The entrypoint is {container["Config"]["Entrypoint"]}, not redis-server'
    assert container['Config']['Cmd'] == ['--version'], f'The command is {container["Config"]["Cmd"]}, not --version'
    assert container['State']['Status'] == 'exited' and container['State']['ExitCode'] == 0, 'redis-version-138-0401 did not finish with exit code 0'
    assert 'Redis server v=8.8.4' in docker('logs', 'redis-version-138-0401').stdout, 'redis-version-138-0401 did not print the Redis version'

# Memory and CPU limits on a running nginx.
if wants('limits-set'):
    container = running('limited-138-0401')
    assert container['Config']['Image'] == 'nginx:1.30.8-alpine', 'limited-138-0401 does not run nginx:1.30.8-alpine'
    memory = container['HostConfig']['Memory']
    assert memory == 128 * 1024 * 1024, f'The memory limit is {memory} bytes, not 128 MiB'
    cpus = container['HostConfig']['NanoCpus']
    assert cpus == 500000000, f'The CPU limit is {cpus / 1e9} CPUs, not 0.5'
