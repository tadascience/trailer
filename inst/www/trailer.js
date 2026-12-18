// Guided tours of Shiny apps, written in R with trailer, and shown with driver.js.
//
// The tours are in the page as JSON, from use_tour(), or come from the server with
// start_tour(). The server knows what a tour does from inputs named after its id:
// <id>_active, <id>_scene and <id>_ended. window.trailer is for what runs in the page,
// such as shinywood when it films a tour.
(function () {
  "use strict";

  // How long a scene waits for its element, in milliseconds.
  const WAIT = 10000;

  // Popups that inputs open outside of their own box.
  const POPUPS = [
    ".selectize-dropdown",
    ".dropdown-menu",
    ".datepicker",
    ".popover",
    ".tooltip",
  ].join(", ");

  const tours = {};
  const states = {};
  let running = null;

  function state(id) {
    if (!states[id]) {
      states[id] = { active: false, scene: null, shown: false, problem: null, waiting: null };
    }
    return states[id];
  }

  function setInput(name, value, event) {
    if (window.Shiny && typeof window.Shiny.setInputValue === "function") {
      window.Shiny.setInputValue(name, value, event ? { priority: "event" } : {});
    }
  }

  // The tours that are in the page, also those that came with renderUI().
  function scan() {
    document.querySelectorAll("script[data-trailer-tour]").forEach((script) => {
      if (script.dataset.trailerRead) return;
      script.dataset.trailerRead = "true";
      try {
        const tour = JSON.parse(script.textContent);
        tours[tour.id] = tour;
        if (script.dataset.trailerStart === "true") whenReady(() => start(tour.id));
      } catch (error) {
        console.error("trailer: a tour could not be read.", error);
      }
    });
  }

  // As with shinywood, an id first, and else a CSS selector. An input is shown with
  // its label, and what draws it when it hides its own element, as selectize does.
  function find(at) {
    return boxed(lookup(at));
  }

  function lookup(at) {
    const same = Array.from(document.querySelectorAll(`[id="${CSS.escape(at)}"]`));
    const input = same.find((element) => element.classList.contains("shiny-bound-input"));
    if (input) {
      const container = input.closest(".shiny-input-container");
      if (container) return container;
      if (input.selectize) return input.selectize.$wrapper[0];
      return input;
    }
    if (same.length > 0) return same[0];
    try {
      return document.querySelector(at);
    } catch (error) {
      return null;
    }
  }

  // Outputs such as tableOutput() and uiOutput() have no box of their own
  // (display: contents). What they contain shows instead: their element when there is
  // one, or else an element over all of them, which driver.js can point at.
  function boxed(element) {
    while (element && getComputedStyle(element).display === "contents") {
      const children = Array.from(element.children).filter(
        (child) => !["SCRIPT", "STYLE", "TEMPLATE"].includes(child.tagName)
      );
      if (children.length === 0) return element;
      if (children.length > 1) return area(children.map(boxed));
      element = children[0];
    }
    return element;
  }

  function area(elements) {
    const boxes = elements
      .filter(isVisible)
      .map((element) => element.getBoundingClientRect());
    let proxy = document.getElementById("trailer-area");
    if (!proxy) {
      proxy = document.createElement("div");
      proxy.id = "trailer-area";
      proxy.setAttribute("aria-hidden", "true");
      document.body.appendChild(proxy);
    }
    if (boxes.length === 0) {
      proxy.style.display = "none";
      return proxy;
    }
    const left = Math.min(...boxes.map((box) => box.left));
    const top = Math.min(...boxes.map((box) => box.top));
    const right = Math.max(...boxes.map((box) => box.right));
    const bottom = Math.max(...boxes.map((box) => box.bottom));
    Object.assign(proxy.style, {
      display: "block",
      left: `${left + window.scrollX}px`,
      top: `${top + window.scrollY}px`,
      width: `${right - left}px`,
      height: `${bottom - top}px`,
    });
    return proxy;
  }

  function isVisible(element) {
    if (!element || !element.isConnected) return false;
    const box = element.getBoundingClientRect();
    if (box.width === 0 && box.height === 0) return false;
    return getComputedStyle(element).visibility !== "hidden";
  }

  function findTab(scene) {
    const root = scene.tabs ? document.getElementById(scene.tabs) : document;
    if (!root) return null;
    const links = root.querySelectorAll(
      "[data-bs-toggle=tab], [data-toggle=tab], [data-bs-toggle=pill], [data-toggle=pill]"
    );
    return Array.from(links).find((link) => link.dataset.value === scene.tab) || null;
  }

  function sleep(ms) {
    return new Promise((resolve) => setTimeout(resolve, ms));
  }

  async function until(test) {
    const end = Date.now() + WAIT;
    while (Date.now() < end) {
      if (test()) return true;
      await sleep(50);
    }
    return test();
  }

  // Opens the tab of a scene and waits for its element. Returns what went wrong.
  async function prepare(scene, st) {
    if (scene.tab) {
      st.waiting = `for the tab "${scene.tab}"`;
      const link = await until(() => findTab(scene)) && findTab(scene);
      if (!link) {
        const where = scene.tabs ? ` in "${scene.tabs}"` : "";
        return `There is no tab "${scene.tab}"${where}.`;
      }
      if (!link.classList.contains("active")) link.click();
    }
    // What it waits for is said when it is asked, as the page changes meanwhile.
    st.waiting = scene.at
      ? () => (find(scene.at) ? `for "${scene.at}" to be visible` : `for "${scene.at}", which nothing matches yet`)
      : null;
    if (scene.at && !(await until(() => isVisible(find(scene.at))))) {
      return find(scene.at)
        ? `"${scene.at}" is not visible.`
        : `Nothing matches "${scene.at}".`;
    }
    return null;
  }

  // With strict, as when it is filmed, a tour that is not there is an error.
  function start(id, options) {
    scan();
    const tour = tours[id];
    if (!tour) {
      const problem = `There is no tour "${id}" in the page: add use_tour() to the UI of the app.`;
      if (options && options.strict) throw new Error(problem);
      console.error(`trailer: ${problem}`);
      return;
    }
    if (running) running.end("closed");
    if (tour.scenes.length === 0) return;

    const st = state(id);
    let ending = "closed";
    let pending = 0;

    const steps = tour.scenes.map((scene) => {
      const popover = { title: scene.title, description: scene.text || "" };
      if (scene.side) popover.side = scene.side;
      const step = { popover };
      // Without its element, the scene is in the middle of the page.
      if (scene.at) step.element = () => find(scene.at) || undefined;
      return step;
    });

    const driver = window.driver.js.driver({
      steps,
      animate: true,
      showProgress: tour.showProgress,
      progressText: "{{current}} of {{total}}",
      nextBtnText: tour.nextBtnText,
      prevBtnText: tour.prevBtnText,
      doneBtnText: tour.doneBtnText,
      popoverClass: "trailer-popover",
      // What the highlighted element opens, such as the choices of a selectize
      // input, is above the overlay, so that it can be seen and clicked during a
      // scene.
      allowedElements: POPUPS,
      onNextClick: () => {
        if (driver.isLastStep()) {
          ending = "done";
          driver.destroy();
        } else {
          go(driver.getActiveIndex() + 1);
        }
      },
      onPrevClick: () => go(driver.getActiveIndex() - 1),
      onHighlighted: (element, step, options) => {
        st.scene = options.index + 1;
        st.shown = true;
        setInput(`${id}_scene`, st.scene);
      },
      onDestroyed: () => finish(),
    });

    async function go(index) {
      const token = ++pending;
      st.shown = false;
      const problem = await prepare(tour.scenes[index], st);
      if (token !== pending || running !== run) return;
      st.waiting = null;
      st.problem = problem ? { scene: index + 1, message: problem } : null;
      if (problem) console.error(`trailer: scene ${index + 1} of "${id}": ${problem}`);
      if (driver.isActive()) driver.moveTo(index);
      else driver.drive(index);
    }

    function finish() {
      if (running !== run) return;
      running = null;
      st.active = false;
      st.scene = null;
      st.shown = false;
      const proxy = document.getElementById("trailer-area");
      if (proxy) proxy.remove();
      setInput(`${id}_active`, false);
      setInput(`${id}_ended`, ending, true);
    }

    const run = {
      id,
      end: (how) => {
        ending = how;
        if (driver.isActive()) driver.destroy();
        else finish();
      },
    };
    running = run;
    st.active = true;
    st.scene = null;
    st.shown = false;
    st.problem = null;
    setInput(`${id}_active`, true);
    go(0);
  }

  function stop(id) {
    if (running && running.id === id) running.end("closed");
  }

  // true when scene n of the tour shows, or else why it does not.
  function showing(id, n) {
    const st = state(id);
    if (st.problem && st.problem.scene === n) {
      return `Scene ${n} of "${id}": ${st.problem.message}`;
    }
    const popover = document.querySelector(".driver-popover");
    if (st.active && st.shown && st.scene === n && isVisible(popover)) return true;
    if (!st.active) return `The tour "${id}" is not showing.`;
    if (st.waiting) {
      const waiting = typeof st.waiting === "function" ? st.waiting() : st.waiting;
      return `Scene ${n} of "${id}" is waiting ${waiting}.`;
    }
    return `The tour "${id}" shows scene ${st.scene}, not ${n}.`;
  }

  // Inputs can be set once Shiny is connected.
  function whenReady(f) {
    const shiny = window.Shiny;
    if (!shiny || (shiny.shinyapp && shiny.shinyapp.isConnected())) {
      f();
    } else if (window.jQuery) {
      window.jQuery(document).one("shiny:connected", () => setTimeout(f, 0));
    } else {
      document.addEventListener("shiny:connected", () => setTimeout(f, 0), { once: true });
    }
  }

  document.addEventListener("click", (event) => {
    const button = event.target.closest && event.target.closest("[data-trailer-start]");
    if (button && button.tagName !== "SCRIPT") start(button.dataset.trailerStart);
  });

  if (window.Shiny && window.Shiny.addCustomMessageHandler) {
    window.Shiny.addCustomMessageHandler("trailer-start", (message) => {
      if (message.tour) tours[message.id] = message.tour;
      start(message.id);
    });
    window.Shiny.addCustomMessageHandler("trailer-stop", (message) => stop(message.id));
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", scan);
  } else {
    scan();
  }

  window.trailer = {
    start,
    stop,
    showing,
    state: (id) => Object.assign({}, state(id)),
  };
})();
