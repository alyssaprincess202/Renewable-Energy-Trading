import { describe, expect, it } from "vitest";

const accounts = simnet.getAccounts();
const address1 = accounts.get("wallet_1")!;

describe("renewable energy trading", () => {
  it("allows energy trading flow", () => {
    simnet.callPublicFn("renewable-energy", "add-energy", [Cl.uint(100), Cl.stringAscii("solar")], address1);
    const listing = simnet.callPublicFn("renewable-energy", "create-listing", [Cl.uint(50), Cl.uint(1000), Cl.stringAscii("solar")], address1);
    expect(listing.result).toBeOk(Cl.uint(1));
  });
});