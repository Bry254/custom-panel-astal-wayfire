local test = "34:15219:kitty: wfctl ls | rg toplevel: toplevel"
print(test:match("(%d+):(%d+):([^:]+):([^:]+):([^:]+)"))