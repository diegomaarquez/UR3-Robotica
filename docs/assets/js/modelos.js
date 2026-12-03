import * as THREE from "three";
import { OrbitControls } from "three/addons/controls/OrbitControls.js";
import { GLTFLoader } from "three/addons/loaders/GLTFLoader.js";
import { MTLLoader } from "three/addons/loaders/MTLLoader.js";
import { OBJLoader } from "three/addons/loaders/OBJLoader.js";

function loadAsset(loader, url) {
  return new Promise((resolve, reject) => {
    loader.load(url, resolve, undefined, reject);
  });
}

async function loadModel(card) {
  const modelUrl = card.dataset.modelSrc;
  if (card.dataset.modelType === "gltf") {
    const gltf = await loadAsset(new GLTFLoader(), modelUrl);
    return gltf.scene;
  }

  const objectLoader = new OBJLoader();
  if (card.dataset.modelType === "obj-mtl") {
    const materials = await loadAsset(new MTLLoader(), card.dataset.materialSrc);
    materials.preload();
    objectLoader.setMaterials(materials);
  }

  const model = await loadAsset(objectLoader, modelUrl);
  if (card.dataset.modelType === "obj") {
    const material = new THREE.MeshStandardMaterial({
      color: 0xaab3b8,
      metalness: 0.08,
      roughness: 0.76,
    });
    model.traverse((child) => {
      if (child instanceof THREE.Mesh) child.material = material;
    });
  }
  return model;
}

function frameModel(model, camera, controls) {
  const bounds = new THREE.Box3().setFromObject(model);
  if (bounds.isEmpty()) throw new Error("El archivo no contiene geometría visible.");

  const center = bounds.getCenter(new THREE.Vector3());
  const size = bounds.getSize(new THREE.Vector3());
  const largestDimension = Math.max(size.x, size.y, size.z);
  if (!Number.isFinite(largestDimension) || largestDimension <= 0) {
    throw new Error("No se pudo calcular el tamaño del modelo.");
  }

  model.position.sub(center);
  const distance = largestDimension * 1.8;
  camera.position.set(distance, distance * 0.7, distance);
  camera.near = largestDimension / 1000;
  camera.far = largestDimension * 100;
  camera.updateProjectionMatrix();
  controls.target.set(0, 0, 0);
  controls.update();
}

function startViewer(card, model) {
  const container = card.querySelector("[data-model-viewer]");
  const placeholder = container.querySelector(".model-viewer-placeholder");
  const scene = new THREE.Scene();
  scene.background = new THREE.Color(0x0b1118);
  scene.add(new THREE.HemisphereLight(0xe4edf4, 0x303943, 2.2));

  const keyLight = new THREE.DirectionalLight(0xffffff, 2.2);
  keyLight.position.set(3, 5, 4);
  scene.add(keyLight);

  const width = Math.max(container.clientWidth, 1);
  const height = Math.max(container.clientHeight, 1);
  const camera = new THREE.PerspectiveCamera(42, width / height, 0.01, 1000);
  const renderer = new THREE.WebGLRenderer({ antialias: true });
  renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
  renderer.setSize(width, height);
  renderer.outputColorSpace = THREE.SRGBColorSpace;
  container.append(renderer.domElement);
  if (placeholder) placeholder.remove();

  const controls = new OrbitControls(camera, renderer.domElement);
  controls.enableDamping = true;
  frameModel(model, camera, controls);
  scene.add(model);

  const resizeObserver = new ResizeObserver(() => {
    const nextWidth = Math.max(container.clientWidth, 1);
    const nextHeight = Math.max(container.clientHeight, 1);
    camera.aspect = nextWidth / nextHeight;
    camera.updateProjectionMatrix();
    renderer.setSize(nextWidth, nextHeight);
  });
  resizeObserver.observe(container);

  renderer.setAnimationLoop(() => {
    controls.update();
    renderer.render(scene, camera);
  });
}

document.querySelectorAll("[data-model-card]").forEach((card) => {
  const button = card.querySelector("[data-load-model]");
  const status = card.querySelector(".model-viewer-status");

  button.addEventListener("click", async () => {
    button.disabled = true;
    status.textContent = "Cargando modelo 3D...";
    try {
      const model = await loadModel(card);
      startViewer(card, model);
      button.textContent = "Visor cargado";
      status.textContent =
        "Arrastra para rotar, usa la rueda para acercar y el botón derecho para desplazar.";
    } catch (error) {
      console.error(`No se pudo cargar el modelo ${card.dataset.modelSrc}`, error);
      status.textContent =
        "No se pudo cargar el modelo. Comprueba la conexión e inténtalo de nuevo.";
      button.disabled = false;
    }
  });
});
