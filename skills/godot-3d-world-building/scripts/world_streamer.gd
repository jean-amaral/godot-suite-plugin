class_name WorldStreamer extends Node

var load_queue: Array[String] = []

func request_chunk(path: String) -> void:
    # Begin background thread request
    var err: Error = ResourceLoader.load_threaded_request(path)
    if err == OK:
        load_queue.append(path)

func _process(_delta: float) -> void:
    for i: int in range(load_queue.size() - 1, -1, -1):
        var path: String = load_queue[i]
        var status: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(path)
        
        if status == ResourceLoader.THREAD_LOAD_LOADED:
            # Resource ready! Instantiate and add to scene
            var chunk: PackedScene = ResourceLoader.load_threaded_get(path) as PackedScene
            if chunk:
                add_child(chunk.instantiate())
            load_queue.remove_at(i)
