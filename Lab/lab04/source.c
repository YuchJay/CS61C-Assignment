struct node {
  int *arr;
  int size;
  struct node *next;
};

void map(struct node *head, int (*f)(int)) {
  if (!head) {
    return;
  }
  for (int i = 0; i < head->size; i++) {
    head->arr[i] = f(head->arr[i]);
  }
  map(head->next, f);
}