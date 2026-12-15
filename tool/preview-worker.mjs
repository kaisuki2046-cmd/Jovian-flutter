// Close local listeners even when the parent console is closed abruptly.
if (process.send) process.once('disconnect', () => process.exit(0));
