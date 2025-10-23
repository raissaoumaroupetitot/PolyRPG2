import { Injectable } from "@angular/core";
import {
  Storage,
  ref,
  getDownloadURL,
  deleteObject,
  uploadBytes,
  listAll,
} from "@angular/fire/storage";

@Injectable({
  providedIn: "root",
})
export class FireStorageService {
  constructor(private storage: Storage) {
    this.fetchAvatars();
  }

  // returns Promise<string[]> of download URLs
  async fetchAvatars(): Promise<string[]> {
    const avatarsRef = ref(this.storage, "images/avatars");
    const avatarsList = await listAll(avatarsRef);
    // map refs -> Promises and await all
    const urlPromises = avatarsList.items.map((itemRef) =>
      getDownloadURL(itemRef)
    );
    return Promise.all(urlPromises);
  }

  // returns Promise<string[]> of download URLs
  async loadAvatar(avatarURL: string) {
    if (avatarURL.startsWith("./asserts/images")) return;
    const avatarRef = ref(this.storage, avatarURL);
    await getDownloadURL(avatarRef)
  }

  async uploadAvatar(imageFile: File): Promise<string> {
    try {
      // Create a reference to the storage location for the image
      const imageRef = ref(this.storage, "images/avatars/" + imageFile.name);

      // Upload the image file
      const uploadResult = await uploadBytes(imageRef, imageFile);
      console.log("Image uploaded successfully!", uploadResult);

      // Get the public download URL for the uploaded image
      const downloadURL = await getDownloadURL(uploadResult.ref);
      console.log("Image Download URL:", downloadURL);
      return downloadURL;
    } catch (error) {
      console.error("Error uploading image:", error);
      throw error;
    }
  }

  async removeImage(path: string): Promise<void> {
    try {
      // Create a reference to the image to be deleted
      const imageRef = ref(this.storage, path);

      // Delete the image
      await deleteObject(imageRef);
      console.log("Image removed successfully from path:", path);
    } catch (error) {
      console.error("Error removing image:", error);
      // Handle specific errors, e.g., if the file doesn't exist
      if ((error as any).code === "storage/object-not-found") {
        console.warn(
          `Attempted to remove image that does not exist at path: ${path}`
        );
      }
      throw error; // Re-throw to allow component to handle deletion failure
    }
  }
}
