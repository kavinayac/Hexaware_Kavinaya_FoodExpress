const { MongoClient } = require("mongodb");

const uri = "mongodb://127.0.0.1:27017/?replicaSet=rs0";
const client = new MongoClient(uri);

async function transferFunds(fromAccountId, toAccountId, amount) {
  if (amount <= 0) {
    throw new Error("Transfer amount must be greater than zero");
  }
  if (fromAccountId === toAccountId) {
    throw new Error("Source and destination accounts must differ");
  }

  const session = client.startSession();

  try {
    let result;

    await session.withTransaction(async () => {
      const accounts = client.db("BankFundsDB").collection("accounts");
      const ledger = client.db("BankFundsDB").collection("transaction_ledger");

      const source = await accounts.findOne(
        { account_id: fromAccountId },
        { session }
      );
      const destination = await accounts.findOne(
        { account_id: toAccountId },
        { session }
      );

      if (!source || !destination) {
        throw new Error("Source or destination account not found");
      }
      if (source.account_status !== "ACTIVE" ||
          destination.account_status !== "ACTIVE") {
        throw new Error("Both accounts must be ACTIVE");
      }
      if (source.balance < amount) {
        throw new Error("Insufficient balance");
      }

      const debit = await accounts.updateOne(
        {
          account_id: fromAccountId,
          account_status: "ACTIVE",
          balance: { $gte: amount }
        },
        { $inc: { balance: -amount } },
        { session }
      );

      if (debit.modifiedCount !== 1) {
        throw new Error("Debit failed; balance may have changed");
      }

      const credit = await accounts.updateOne(
        {
          account_id: toAccountId,
          account_status: "ACTIVE"
        },
        { $inc: { balance: amount } },
        { session }
      );

      if (credit.modifiedCount !== 1) {
        throw new Error("Credit failed");
      }

      await ledger.insertMany(
        [
          {
            account_id: fromAccountId,
            transaction_type: "TRANSFER_DEBIT",
            amount,
            transaction_time: new Date()
          },
          {
            account_id: toAccountId,
            transaction_type: "TRANSFER_CREDIT",
            amount,
            transaction_time: new Date()
          }
        ],
        { session }
      );

      result = {
        status: "SUCCESS",
        fromAccountId,
        toAccountId,
        amount
      };
    }, {
      readConcern: { level: "snapshot" },
      writeConcern: { w: "majority" },
      readPreference: "primary"
    });

    return result;
  } catch (error) {
    console.error("Transfer rolled back:", error.message);
    throw error;
  } finally {
    await session.endSession();
  }
}

async function main() {
  try {
    await client.connect();

    const result = await transferFunds(101, 102, 1000);
    console.log(result);
  } catch (error) {
    console.error(error.message);
  } finally {
    await client.close();
  }
}

main();
