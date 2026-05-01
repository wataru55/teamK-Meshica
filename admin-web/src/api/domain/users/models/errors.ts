export class UsersInputError extends Error {
  constructor(message: string) {
    super(message);
    this.name = "UsersInputError";
  }
}
