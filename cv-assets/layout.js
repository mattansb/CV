// Match the resume structure expected by my_css.css before Paged.js starts.
window.PagedConfig = window.PagedConfig || {};
window.PagedConfig.before = async () => {
  const aside = document.getElementById("aside");
  const main = document.getElementById("main");
  const title = document.getElementById("title");
  if (!aside || !main || !title) throw new Error("Resume sections are missing");

  // Convert Pandoc endnotes to the inline representation used by pagedown's hooks.
  const endnotes = document.querySelector("section.footnotes");
  if (endnotes) {
    for (const reference of document.querySelectorAll('a.footnote-ref[href^="#fn"]')) {
      const note = document.getElementById(reference.getAttribute("href").slice(1));
      if (!note) throw new Error(`Missing footnote: ${reference.getAttribute("href")}`);
      const footnote = document.createElement("span");
      footnote.className = "footnote";
      footnote.id = note.id;
      footnote.dataset.pagedownFootnoteNumber = reference.textContent.trim();
      footnote.innerHTML = note.innerHTML;
      footnote.querySelectorAll(".footnote-back").forEach((link) => link.remove());
      reference.replaceWith(footnote);
    }
    endnotes.remove();
  }

  aside.classList.add("aside");
  // Avoid Quarto's special `aside` div, which is converted to a margin column.
  main.querySelectorAll(".resume-aside").forEach((el) => el.classList.add("aside"));
  const heading = title.querySelector("h2");
  const name = document.createElement("h1");
  name.innerHTML = heading.innerHTML;
  heading.replaceWith(name);

  for (const section of main.querySelectorAll(".level2")) {
    if (section === title) continue;
    section.classList.add("main-block");
    if (section.dataset.concise) section.classList.add("concise");
    const sectionHeading = section.querySelector(":scope > h2");
    if (sectionHeading && !sectionHeading.querySelector(":scope > i")) {
      const icon = document.createElement("i");
      icon.className = `fa fa-${section.dataset.icon || "bookmark"}`;
      sectionHeading.prepend(icon);
    }
  }

  for (const block of main.querySelectorAll(".level3")) {
    const heading = block.querySelector(":scope > h3");
    const paragraphs = [...block.children].filter((child) => child.tagName === "P");
    if (!heading || paragraphs.length < 3) {
      throw new Error(`Invalid resume block: ${block.id}`);
    }
    const [place, location, date] = paragraphs;
    const dateBox = document.createElement("div");
    dateBox.className = "date";
    if (date.textContent.trim() !== "N/A") {
      for (const part of date.textContent.trim().split(" - ").slice(0, 2)) {
        const span = document.createElement("span");
        span.textContent = part;
        dateBox.append(span);
      }
    }
    date.remove();
    const decorator = document.createElement("div");
    decorator.className = "decorator";
    const details = document.createElement("div");
    details.className = "details";
    const header = document.createElement("header");
    header.append(heading);
    if (place.textContent.trim() !== "N/A") {
      const span = document.createElement("span");
      span.className = "place";
      span.innerHTML = place.innerHTML;
      header.append(span);
    }
    if (location.textContent.trim() !== "N/A") {
      const span = document.createElement("span");
      span.className = "location";
      span.innerHTML = '<i class="fa fa-map-marker-alt"></i> ' + location.innerHTML;
      header.append(span);
    }
    place.remove();
    location.remove();
    const content = document.createElement("div");
    for (const node of [...block.childNodes]) {
      if (node.nodeType === Node.ELEMENT_NODE && node.classList.contains("aside")) continue;
      content.append(node);
    }
    details.append(header, content);
    block.prepend(dateBox, decorator, details);
    block.classList.add("blocks");
  }
};
