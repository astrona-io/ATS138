# A new nginx container runs in the background.
if wants('web-running'):
    container = running('web-138-0101')
    image = container['Config']['Image']
    assert image == 'nginx:1.30.8-alpine', f'web-138-0101 runs {image}, not nginx:1.30.8-alpine'

# The redis container from the start is stopped, not removed or replaced.
if wants('cache-stopped'):
    container = inspect('container', 'cache-138-0101')
    assert container['Id'] == read_file('/var/lib/astrona-lab/cache.id'), 'cache-138-0101 is not the container the lab started with'
    status = container['State']['Status']
    assert status == 'exited', f'cache-138-0101 is {status}, not exited'

# The exited busybox container is gone.
if wants('old-removed'):
    docker('version')
    assert not exists('container', 'old-138-0101'), 'The container old-138-0101 still exists'

# The created container was started, not replaced.
if wants('job-running'):
    container = running('job-138-0101')
    assert container['Id'] == read_file('/var/lib/astrona-lab/job.id'), 'job-138-0101 is not the container the lab created'
