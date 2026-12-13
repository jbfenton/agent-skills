# Choosing a shape

Most components are plain props components, and that's the right answer. Reach for a heavier shape only when the call sites from step 2 read badly without it.

## Plain props with a variant map

For one element with a few visual options. Variants are enums, never a pile of booleans:

```tsx
<Badge tone="warning" size="sm">Past due</Badge>
```

Two or three enums (`tone`, `size`, `emphasis`) cover most needs. When the enums start interacting ("`ghost` only works with `sm`"), that's a sign the component is two components.

## Explicit variant components

For components whose **structure** changes between uses. A component that grew `isRefund`, `isPartial` and `showNotes` booleans:

```tsx
// Before: which parts render? Which combinations are valid?
<PaymentForm isRefund isPartial={false} showNotes orderId={id} />
```

becomes named components that each compose the shared parts they need:

```tsx
// After: each name says what renders
<ChargeForm orderId={id} />
<RefundForm orderId={id} />
<PartialRefundForm orderId={id} />

function RefundForm({ orderId }: { orderId: string }) {
  return (
    <RefundProvider orderId={orderId}>
      <PaymentForm.Frame>
        <PaymentForm.Amount />
        <PaymentForm.Notes />
        <PaymentForm.Submit>Refund</PaymentForm.Submit>
      </PaymentForm.Frame>
    </RefundProvider>
  )
}
```

Each variant is easy to read and change on its own. The shared parts stay in one place.

## Compound components

For a set of parts that share state, where callers decide the arrangement: tabs, accordions, steppers, selects, forms with parts.

```tsx
<Stepper value={step} onValueChange={setStep}>
  <Stepper.List>
    <Stepper.Step value="cart">Cart</Stepper.Step>
    <Stepper.Step value="ship">Shipping</Stepper.Step>
    <Stepper.Step value="pay">Payment</Stepper.Step>
  </Stepper.List>
  <Stepper.Panel value="cart"><Cart /></Stepper.Panel>
  …
</Stepper>
```

The root owns the state (or receives it, if controlled) and provides it through context (`state.md`). Each part reads the context. Parts used outside their root throw a clear error naming the root.

The cost: more exports and more to learn. Use it when callers genuinely rearrange or omit parts, not to split one fixed layout into pieces.

## Children and named slots

`children` is the default way to fill a component. When there are two or three distinct regions, use named slot props:

```tsx
<PageHeader
  title="Invoices"
  actions={<Button>New invoice</Button>}
  breadcrumb={<Breadcrumb items={trail} />}
/>
```

Slot props suit fixed regions with a fixed layout. Once callers want to reorder or repeat regions, switch to compound parts.

## Render functions

For when the component owns data and the caller decides how each item looks:

```tsx
<DataTable rows={invoices} renderRow={(invoice) => <InvoiceRow invoice={invoice} />} />
```

If the function receives nothing from the component, it's structure: use children instead.

## Signs the shape is wrong

- A boolean that adds, removes or swaps a part.
- Props that are only valid together, or only when another prop has a certain value.
- `renderX` props that receive no arguments.
- A component body that is mostly conditionals on its own props.
- A call site that needs a comment to say what it renders.
- Two components with the same job and slightly different props: merge them, or make the difference a variant.
