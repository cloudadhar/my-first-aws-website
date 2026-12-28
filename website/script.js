// user-data.sh writes server-info.json when the server first starts.
// This script reads that file and fills in the page.
const show = (id, text) => { document.getElementById(id).textContent = text; };

fetch("server-info.json", { cache: "no-store" })
  .then((response) => {
    if (!response.ok) throw new Error("server-info.json not found");
    return response.json();
  })
  .then((info) => {
    show("name", info.name);
    document.title = `${info.name}: my first server on AWS`;
    show("address", location.hostname);
    for (const key of ["instanceId", "instanceType", "region", "zone"]) show(key, info[key]);
    show("readyAt", new Date(info.readyAt).toLocaleString("en-IN", { dateStyle: "medium", timeStyle: "short" }));
    for (const key of ["eventName", "eventTopic", "eventSpeaker", "eventDate", "eventVenue", "eventHost"]) {
      if (info[key]) show(key, info[key]);
    }
    show("status", "Running");
    document.getElementById("status").className = "ok";
  })
  .catch(() => show("status", "No server details yet. They appear when this page runs on EC2 with user-data.sh."));
