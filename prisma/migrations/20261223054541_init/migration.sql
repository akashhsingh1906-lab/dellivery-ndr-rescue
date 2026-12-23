-- CreateEnum
CREATE TYPE "ShipmentStatus" AS ENUM ('NDR_RECEIVED', 'CONTACTED', 'AWAITING_RESPONSE', 'RETRY_SCHEDULED', 'ADDRESS_UPDATED', 'PREPAID_REQUESTED', 'RESCUED', 'RTO_CONFIRMED', 'OPTED_OUT', 'HUMAN_TAKEOVER');

-- CreateEnum
CREATE TYPE "ConversationStatus" AS ENUM ('ACTIVE', 'WAITING', 'RESOLVED', 'CLOSED', 'HUMAN_TAKEOVER');

-- CreateEnum
CREATE TYPE "MessageRole" AS ENUM ('CUSTOMER', 'AGENT', 'SYSTEM', 'HUMAN');

-- CreateEnum
CREATE TYPE "ShipmentEventType" AS ENUM ('NDR_RECEIVED', 'CUSTOMER_CONTACTED', 'CUSTOMER_REPLIED', 'REMINDER_SENT', 'SLOT_UPDATED', 'ADDRESS_UPDATED', 'PREPAID_SELECTED', 'RTO_CONFIRMED', 'CUSTOMER_OPTED_OUT', 'HUMAN_TAKEOVER', 'CONVERSATION_RESOLVED', 'ERROR');

-- CreateEnum
CREATE TYPE "OperationStatus" AS ENUM ('PENDING', 'SUCCEEDED', 'FAILED', 'UNKNOWN');

-- CreateTable
CREATE TABLE "Shipment" (
    "id" TEXT NOT NULL,
    "awb" TEXT NOT NULL,
    "tmsShipmentId" TEXT,
    "orderId" TEXT,
    "brand" TEXT,
    "customerName" TEXT,
    "customerPhoneEncrypted" TEXT,
    "ndrReason" TEXT,
    "status" "ShipmentStatus" NOT NULL DEFAULT 'NDR_RECEIVED',
    "language" TEXT,
    "address" TEXT,
    "pincode" TEXT,
    "landmark" TEXT,
    "newDeliverySlot" TEXT,
    "rawTmsPayload" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Shipment_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Conversation" (
    "id" TEXT NOT NULL,
    "shipmentId" TEXT NOT NULL,
    "status" "ConversationStatus" NOT NULL DEFAULT 'ACTIVE',
    "language" TEXT,
    "outcome" TEXT,
    "reminderSent" BOOLEAN NOT NULL DEFAULT false,
    "optedOut" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Conversation_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Message" (
    "id" TEXT NOT NULL,
    "conversationId" TEXT NOT NULL,
    "role" "MessageRole" NOT NULL,
    "content" TEXT NOT NULL,
    "language" TEXT,
    "metadata" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Message_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ShipmentEvent" (
    "id" TEXT NOT NULL,
    "shipmentId" TEXT NOT NULL,
    "type" "ShipmentEventType" NOT NULL,
    "description" TEXT NOT NULL,
    "metadata" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ShipmentEvent_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "TmsOperation" (
    "id" TEXT NOT NULL,
    "shipmentId" TEXT NOT NULL,
    "idempotencyKey" TEXT NOT NULL,
    "action" TEXT NOT NULL,
    "requestHash" TEXT NOT NULL,
    "status" "OperationStatus" NOT NULL DEFAULT 'PENDING',
    "attempts" INTEGER NOT NULL DEFAULT 0,
    "response" JSONB,
    "lastError" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "TmsOperation_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "Shipment_awb_key" ON "Shipment"("awb");

-- CreateIndex
CREATE INDEX "Shipment_status_idx" ON "Shipment"("status");

-- CreateIndex
CREATE INDEX "Shipment_createdAt_idx" ON "Shipment"("createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "Conversation_shipmentId_key" ON "Conversation"("shipmentId");

-- CreateIndex
CREATE INDEX "Conversation_status_idx" ON "Conversation"("status");

-- CreateIndex
CREATE INDEX "Message_conversationId_createdAt_idx" ON "Message"("conversationId", "createdAt");

-- CreateIndex
CREATE INDEX "ShipmentEvent_shipmentId_createdAt_idx" ON "ShipmentEvent"("shipmentId", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "TmsOperation_idempotencyKey_key" ON "TmsOperation"("idempotencyKey");

-- CreateIndex
CREATE INDEX "TmsOperation_shipmentId_idx" ON "TmsOperation"("shipmentId");

-- CreateIndex
CREATE INDEX "TmsOperation_status_idx" ON "TmsOperation"("status");

-- AddForeignKey
ALTER TABLE "Conversation" ADD CONSTRAINT "Conversation_shipmentId_fkey" FOREIGN KEY ("shipmentId") REFERENCES "Shipment"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Message" ADD CONSTRAINT "Message_conversationId_fkey" FOREIGN KEY ("conversationId") REFERENCES "Conversation"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ShipmentEvent" ADD CONSTRAINT "ShipmentEvent_shipmentId_fkey" FOREIGN KEY ("shipmentId") REFERENCES "Shipment"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "TmsOperation" ADD CONSTRAINT "TmsOperation_shipmentId_fkey" FOREIGN KEY ("shipmentId") REFERENCES "Shipment"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
